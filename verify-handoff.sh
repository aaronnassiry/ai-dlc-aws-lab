#!/usr/bin/env bash
# Checks that your Inception hand-off is complete.
#
# Read-only: this script never calls AWS and never changes a file. It only looks at
# what is in aidlc-docs/ and prints a checklist.
#
# Run it from the Kiro terminal:
#   bash /awslabs/verify-handoff.sh
#
# AI-DLC adapts filenames to the work, so this checks for the SHAPE of each artifact
# rather than one exact path. A warning is not a failure - read what it says.

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
docs="$root/aidlc-docs"
inception="$docs/inception"

pass=0
fail=0
warn=0

GREEN=$'\033[32m'; YELLOW=$'\033[33m'; RED=$'\033[31m'; CYAN=$'\033[36m'; GRAY=$'\033[90m'; RESET=$'\033[0m'

report() {
    local status="$1" label="$2" detail="${3:-}"
    case "$status" in
        PASS) printf '  %s[ PASS ]%s ' "$GREEN" "$RESET"; pass=$((pass + 1)) ;;
        WARN) printf '  %s[ WARN ]%s ' "$YELLOW" "$RESET"; warn=$((warn + 1)) ;;
        *)    printf '  %s[ FAIL ]%s ' "$RED" "$RESET"; fail=$((fail + 1)) ;;
    esac
    printf '%s\n' "$label"
    if [[ -n "$detail" ]]; then printf '           %s%s%s\n' "$GRAY" "$detail" "$RESET"; fi
}

# Prints the .md files under a directory (recursively), one per line.
find_docs() {
    [[ -d "$1" ]] || return 0
    find "$1" -type f -name '*.md' 2>/dev/null | sort
}

# Counts non-empty lines on stdin.
count_lines() { grep -c . || true; }

# "1 file" / "3 files"
files() { if [[ "$1" -eq 1 ]]; then echo "1 file"; else echo "$1 files"; fi; }

echo
printf '%sInception hand-off check%s\n' "$CYAN" "$RESET"
echo "Workspace: $root"
echo

if [[ ! -d "$docs" ]]; then
    printf '  %s[ FAIL ] No aidlc-docs/ folder found.%s\n' "$RED" "$RESET"
    echo "           The workflow has not written anything yet. Start it in the Kiro chat"
    echo "           with a prompt that begins 'Using AI-DLC, ...'."
    echo
    exit 1
fi

# --- 1. Workflow state ------------------------------------------------------
state="$docs/aidlc-state.md"
if [[ -f "$state" ]]; then
    report PASS 'Workflow state file exists (aidlc-state.md)'
    # aidlc-state.md ALWAYS lists a Construction section with unchecked stages, so a bare
    # mention of the word proves nothing. Only flag it if Construction is the current phase
    # or one of its stages is actually ticked.
    construction_started=0
    if grep -Eiq '^\s*-?\s*\*{0,2}Current Phase\*{0,2}\s*:\s*\**\s*CONSTRUCTION' "$state"; then
        construction_started=1
    fi
    if awk 'BEGIN{IGNORECASE=1; inc=0; found=0}
            tolower($0) ~ /^#+.*construction/ { inc=1; next }
            inc && tolower($0) ~ /^#+.*(operation|inception|notes)/ { inc=0 }
            inc && $0 ~ /^[ \t]*-[ \t]*\[x\]/ { found=1 }
            END { exit found ? 0 : 1 }' "$state"; then
        construction_started=1
    fi
    if [[ $construction_started -eq 1 ]]; then
        report WARN 'aidlc-state.md shows Construction has started' \
            'This lab is Inception only. Check you did not approve a plan that continues into Construction.'
    fi
else
    report FAIL 'Workflow state file missing (aidlc-state.md)'
fi

# --- 2. Audit trail, and evidence you used a gate ---------------------------
audit="$docs/audit.md"
if [[ -f "$audit" ]]; then
    report PASS 'Audit trail exists (audit.md)'
    # Match the natural phrasings: "request changes", "requested changes", "requesting
    # change", "changes requested", or a revision.
    if grep -Eiq 'request[a-z]*[[:space:]]+chang|chang[a-z]*[[:space:]]+request[a-z]*|revis' "$audit"; then
        report PASS 'Audit trail records at least one request for changes' \
            'This is the proof you corrected Kiro at a gate instead of editing a file by hand.'
    else
        report WARN 'No request for changes found in audit.md' \
            'If you corrected an artifact by editing it directly, the correction never reached the audit trail or the AI context. Re-read Task 4.'
    fi
else
    report FAIL 'Audit trail missing (audit.md)'
fi

# --- 3. Execution plan ------------------------------------------------------
plans="$(find_docs "$inception/plans")"
exec_plan="$(printf '%s\n' "$plans" | grep -E 'execution-plan[^/]*$' | head -n1 || true)"
if [[ -n "$exec_plan" ]]; then
    report PASS 'Execution plan exists' "$(basename "$exec_plan")"
else
    report FAIL 'Execution plan missing' 'Expected a file named execution-plan.md under aidlc-docs/inception/plans/.'
fi

# --- 4. Reverse engineering (either Kiro ran it, or you used the fallback) ---
re_count="$(find_docs "$inception/reverse-engineering" | count_lines)"
if [[ "$re_count" -gt 0 ]]; then
    report PASS "Reverse engineering artifacts present ($(files "$re_count"))"
else
    # Not a failure. AI-DLC skips Reverse Engineering when it finds existing artifacts.
    report WARN 'No reverse engineering artifacts in aidlc-docs/' \
        'Fine if Kiro reported the stage as skipped - it skips when context already exists. Only worth acting on if it never ran and never explained why: see reference/README.md for the prepared set.'
fi

# --- 5. Requirements, and whether you answered the questions ----------------
reqs="$(find_docs "$inception/requirements")"
req_count="$(printf '%s\n' "$reqs" | count_lines)"
if [[ "$req_count" -gt 0 ]]; then
    report PASS "Requirements artifacts present ($(files "$req_count"))"
else
    report FAIL 'No requirements artifacts'
fi

# AI-DLC writes a questions file per stage, each with its own [Answer]: tags - including
# stages you have not reached yet. So count per file and name them.
req_pending=""
late_pending=""
while IFS= read -r f; do
    [[ -n "$f" ]] || continue
    # An unanswered tag is "[Answer]:" with nothing but whitespace after it.
    empty="$(grep -Ec '^\s*\[Answer\]:\s*$' "$f" || true)"
    if [[ "$empty" -gt 0 ]]; then
        name="$(basename "$f")"
        if [[ "$name" == *requirement* ]]; then
            req_pending="${req_pending:+$req_pending, }$name ($empty)"
        else
            late_pending="${late_pending:+$late_pending, }$name ($empty)"
        fi
    fi
done <<< "$(printf '%s\n%s\n' "$plans" "$reqs")"

if [[ -z "$req_pending" && -z "$late_pending" ]]; then
    report PASS 'Every [Answer]: tag has been filled in'
else
    if [[ -n "$req_pending" ]]; then
        report FAIL "Requirements questions are unanswered: $req_pending" \
            'Fill in each [Answer]: tag, SAVE the file, then tell Kiro you have answered. This is Task 2 and the workflow waits here.'
    fi
    if [[ -n "$late_pending" ]]; then
        report WARN "Later-stage questions still open: $late_pending" \
            'Each stage writes its own questions. These are answered as you reach that stage, so this is expected mid-run and only a problem at the end.'
    fi
fi

# --- 6. User stories --------------------------------------------------------
stories_count="$(find_docs "$inception" | grep -E 'user-stories|(^|[^a-z])stories([^a-z]|$)' | count_lines)"
if [[ "$stories_count" -gt 0 ]]; then
    report PASS "User stories present ($(files "$stories_count"))"
else
    report FAIL 'No user stories found' 'Expected stories.md under aidlc-docs/inception/user-stories/.'
fi

# --- 7. Units of work -------------------------------------------------------
# Exclude anything under plans/: "unit-of-work-plan.md" is the questionnaire for the stage,
# not the artifact it produces.
units="$(find_docs "$inception" | grep -Ev '/plans/' | grep -E '(unit-of-work|units)[^/]*$' || true)"
units_count="$(printf '%s\n' "$units" | count_lines)"
if [[ "$units_count" -gt 0 ]]; then
    report PASS "Units of work present ($(files "$units_count"))"
    if ! printf '%s\n' "$units" | grep -q 'story-map'; then
        report WARN 'No story-to-unit map found' \
            'Not every run produces one. If it is missing you should still be able to say which stories sit in which unit.'
    fi
else
    report FAIL 'No units of work found' 'Expected unit-of-work.md under aidlc-docs/inception/application-design/.'
fi

# --- 8. Decision register (the artifact this lab adds) ----------------------
#
# The register is the lab's own artifact rather than part of the AI-DLC hand-off, so
# nothing here is allowed to FAIL.
register="$(find_docs "$docs" | grep -E 'decision-register[^/]*$' | head -n1 || true)"
if [[ -z "$register" ]]; then
    report WARN 'Decision register not found in the hand-off' \
        'Task 5 copies templates/decision-register.md into aidlc-docs/inception/. The AI-DLC artifacts above are unaffected.'
else
    report PASS 'Decision register exists' "$(basename "$register")"

    # Judge ONLY filled-in table rows: the template's own instructions explain what one-way
    # and two-way mean, so scanning the whole file would pass an empty register.
    rows="$(grep -E '^\s*\|' "$register" | grep -Ev '^\s*\|\s*-+' | grep -Ev '^\s*\|\s*#\s*\|' || true)"
    classified="$(printf '%s\n' "$rows" | grep -Eic 'one-way|two-way' || true)"
    one_way="$(printf '%s\n' "$rows" | grep -Eic 'one-way' || true)"
    if [[ "$classified" -ge 4 ]]; then
        report PASS "$classified decision(s) classified one-way or two-way"
    else
        report WARN "Only $classified decision(s) classified in the register" \
            'The register ships classified, so this usually means your copy predates Task 5 or was overwritten.'
    fi
    if [[ "$one_way" -gt 0 ]]; then
        report PASS "$one_way decision(s) marked one-way"
    fi
fi

# --- Summary ----------------------------------------------------------------
line="$(printf '%*s' 68 '' | tr ' ' '-')"
echo
echo "$line"
echo "  $pass passed, $fail failed, $warn warning(s)"
echo "$line"
echo

if [[ $fail -eq 0 ]]; then
    printf '%sYour Inception hand-off is complete.%s\n' "$GREEN" "$RESET"
    echo "Walk it once more in the Explorer so you can point to where each artifact lives."
    echo
    exit 0
fi

printf '%sYour hand-off is not complete yet. Work the FAIL lines above.%s\n' "$RED" "$RESET"
echo
exit 1
