https://github.com/awslabs/aidlc-workflows <br>
https://bit.ly/4iYMQkj

# Using `awslabs/aidlc-workflows` with Claude Code

This guide summarizes how to install, configure, and run [AWS Labs' AI-DLC Workflows (`awslabs/aidlc-workflows`)](https://github.com/awslabs/aidlc-workflows) with **Claude Code**, including all available commands, the 33 lifecycle stages across 5 phases, and options for auto-invoking `/aidlc`.

---

## 1. Setup & Quick Start

AI-DLC integrates with **Claude Code** (Anthropic's terminal/IDE coding agent—either with an Anthropic account or via [Claude Code on Amazon Bedrock](https://code.claude.com/docs/en/amazon-bedrock)). It runs via local repository files, hooks, and the `/aidlc` slash command ([AI-DLC Docs](https://awslabs.github.io/aidlc-workflows/)).

1. **Install the `aidlc` CLI (macOS / Linux / WSL)** — installs the native `aidlc` binary with no Bun or Node.js dependency ([GitHub - awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows)):
   ```bash
   curl -fsSL https://github.com/awslabs/aidlc-workflows/releases/latest/download/install.sh | sh
   ```
   *(Open a fresh terminal window if `aidlc` isn't picked up in your `PATH` right away.)*

2. **Configure your project repo for Claude Code** ([GitHub - awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows)):
   ```bash
   cd /path/to/your-project
   aidlc config --harness claude
   aidlc version   # → aidlc 2.11.5 (runtime 2.11.5)
   aidlc doctor    # → 0 problems, 0 warnings. Your install is ready.

   Add --verbose to aidlc doctor to see every individual check. You can also run /aidlc --doctor inside Claude Code, which runs the same check.

   ```
   Personal preferences are stored in `.claude/settings.local.json` and `aidlc.settings.local.json` (both git-ignored), while shared workflow files can be committed so teammates get the same setup ([01-getting-started.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/01-getting-started.md)).

3. **Launch Claude Code and start a workflow** ([01-getting-started.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/01-getting-started.md)):
   ```bash
   claude --dangerously-skip-permissions '/aidlc'
   ```
   Inside Claude Code, run:
   ```text
   /aidlc "Build a REST API for inventory management"
   ```
   Claude Code will scan your workspace, ask clarifying questions, let you select a workflow profile (such as `poc`, `express`, `classic`, or `feature`), and pause at **human approval gates** between stages ([Medium - AI-DLC Plans](https://paul-hackenberger.medium.com/stop-over-ceremony-ing-ai-delivery-how-aws-aidlc-workflows-routes-work-across-plans-d75c931c1026)). AWS recommends using a strong reasoning model such as Claude Opus ([GitHub - awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows)).

---

## 2. Commands Available in Claude Code

When configured with `--harness claude`, AI-DLC installs **43 slash commands** (skills under `.claude/skills/`) plus the full `/aidlc` subcommand and flag surface ([17-skills.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/17-skills.md), [12-cli-commands.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/12-cli-commands.md)).

### Standalone Slash Commands (43 total)

| Category | Count | Commands | Purpose |
| :--- | :---: | :--- | :--- |
| **Orchestrator** | 1 | `/aidlc` | Main entry point: proposes a plan from your prompt, or resumes the active workflow ([17-skills.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/17-skills.md)) |
| **Init, Compose, Knowledge & Support** | 4 | `/aidlc-init`, `/aidlc-compose`, `/aidlc-knowledge`, `/aidlc-issue-report` | Start a new intent (`/aidlc-init`), force adaptive plan composition (`/aidlc-compose`), manage DocumentKB (`/aidlc-knowledge`), or export redacted diagnostics (`/aidlc-issue-report`) ([17-skills.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/17-skills.md)) |
| **Session Views** | 3 | `/aidlc-session-cost`, `/aidlc-replay`, `/aidlc-outcomes-pack` | Read-only workflow cost, replay, and outcomes reports ([17-skills.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/17-skills.md)) |
| **Scope-Runners** | 5 | `/aidlc-bugfix`, `/aidlc-express`, `/aidlc-feature`, `/aidlc-mvp`, `/aidlc-security-patch` | Run the full workflow with a fixed scope and no plan-selection prompt (equivalent to `/aidlc --scope <name>`) ([17-skills.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/17-skills.md)) |
| **Stage-Runners** | 30 | `/aidlc-<stage-slug>` (e.g., `/aidlc-requirements-analysis`, `/aidlc-reverse-engineering`, `/aidlc-user-stories`, `/aidlc-domain-design`, `/aidlc-units-generation`, `/aidlc-code-generation`, `/aidlc-team-formation`, plus 23 other stage slugs) | Run a single stage in isolation without advancing the main workflow (equivalent to `/aidlc --stage <slug> --single`). Plugin stages use their plugin-prefixed name (e.g., `/test-pro-integration`) ([17-skills.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/17-skills.md)) |

*(Stage-runner commands are auto-generated 1-to-1 from the compiled stage graph via `aidlc engine gen runners`, so custom stages automatically get their own `/aidlc-<stage>` command ([17-skills.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/17-skills.md)).)*

### `/aidlc` Subcommands & Flags

From [`docs/guide/12-cli-commands.md`](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/12-cli-commands.md) and [`04-phases-and-stages`](https://awslabs.github.io/aidlc-workflows/guide/04-phases-and-stages/):

- **Workflow & Navigation**
  - `/aidlc [scope]` or `/aidlc [description]` — start a workflow with an explicit scope or let the agent propose a plan
  - `/aidlc compose "<task>"` / `/aidlc compose --report <path>` — propose a tailored `EXECUTE/SKIP` plan (or triage a scan report)
  - `/aidlc --new-scope '<task>'` — synthesize a custom plan even when a stock scope matches
  - `/aidlc park` — pause the active workflow at the current stage boundary
  - `/aidlc --stage <slug|#>` / `/aidlc --phase <name>` — jump to a stage or phase (`/aidlc --stage <name> --single` runs one stage without advancing)
  - `/aidlc --scope <name>` — switch or run under a specific scope (e.g., `enterprise`, `poc`)
- **Intents & Multi-Repo**
  - `/aidlc intent [name]` (`--all` includes archived) — list or switch intents
  - `/aidlc intent archive <name>` / `unarchive <name>` — archive or restore an intent
  - `/aidlc intent add-repo <name> [--url <address>]` / `remove-repo <name>` — attach or remove sibling repos
  - `/aidlc intent set-repos <name,...>` (`--all`) — set the exact sibling repos for the active intent
  - `/aidlc intent add-checkout <path>` / `remove-checkout <path>` — include or exclude external worktrees in review
- **Spaces & DocumentKB**
  - `/aidlc space [name]` — list or switch spaces
  - `/aidlc space-create <name>` — create a new space
  - `/aidlc knowledge <verb>` — `onboard`, `sync`, `list`, `show`, `associate`, `dissociate`, `rebind`, `summarize`
- **Team Construction & Units**
  - `/aidlc team-board [--snapshot] [--space <name>] [--intent <name>]` — view Unit progress, claims, and merge readiness
  - `/aidlc --claim <unit> [--team <label>] [--rhythm <per-stage|unit-end>]` and `/aidlc --release <unit>` — claim or release a team-owned Unit
  - `/aidlc unit adopt <unit>`, `participate`, `share`, `publish <unit> [--commit [--include <path>]...]`, `pin <unit>`, `gate <unit>`, `land <unit>`, `merge-status <unit>`, `status` — multi-team branch, publish, gate, and merge lifecycle
- **Config, Plugins & Diagnostics**
  - `/aidlc --status` — read-only workflow status
  - `/aidlc --config [section]` — conversational policy setup
  - `/aidlc config get <guard-policy|plan-approval|summary-confirmation>` and `/aidlc config list [--json]` — inspect settings
  - `/aidlc plugin validate [path]` and `/aidlc plugin build <harness> [outDir]` — validate or build plugins
  - `/aidlc <plugin command> [args]` — run installed plugin commands
  - `/aidlc --doctor [--check-updates]` and `/aidlc --doctor --export` — health check and redacted diagnostic export

### Terminal `aidlc` CLI Commands (outside Claude Code)

In your shell, the native `aidlc` binary provides `aidlc config --harness claude`, `aidlc doctor`, `aidlc --help`, `aidlc engine gen runners`, and `aidlc engine gen scope-table` ([Home - AI-DLC Docs](https://awslabs.github.io/aidlc-workflows/), [17-skills.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/17-skills.md), [Medium - AI-DLC Plans](https://paul-hackenberger.medium.com/stop-over-ceremony-ing-ai-delivery-how-aws-aidlc-workflows-routes-work-across-plans-d75c931c1026)).

---

## 3. All 5 Phases & 33 Stages

From [`docs/reference/diagrams.md`](https://github.com/awslabs/aidlc-workflows/blob/main/docs/reference/diagrams.md). Phases 1–4 correspond to the **30 stage-runner commands** (`/aidlc-<stage-slug>`):

| Phase | Stages (33 total) |
| :--- | :--- |
| **0. Initialization** *(3 stages — auto-proceed, handled by `/aidlc` or `/aidlc-init`)* | `0.1` Workspace Scaffold, `0.2` Workspace Detection, `0.3` State Init |
| **1. Ideation** *(7 stages)* | `1.1` Intent Capture & Framing, `1.2` Market Research, `1.3` Feasibility & Constraints, `1.4` Scope Definition, `1.5` Team Formation, `1.6` Rough Mockups, `1.7` Approval & Handoff |
| **2. Inception** *(9 stages)* | `2.1` Reverse Engineering, `2.2` Practices Discovery, `2.3` Requirements Analysis, `2.4` User Stories, `2.5` Refined Mockups, `2.6` Domain Design, `2.7` Units Generation, `2.8` Contract Design, `2.9` Delivery Planning |
| **3. Construction** *(7 stages)* | `3.1` Functional Design, `3.2` NFR Requirements, `3.3` NFR Design, `3.4` Infrastructure Design, `3.5` Code Generation, `3.6` Build and Test, `3.7` CI Pipeline |
| **4. Operation** *(7 stages)* | `4.1` Deployment Pipeline, `4.2` Environment Provisioning, `4.3` Deployment Execution, `4.4` Observability Setup, `4.5` Incident Response, `4.6` Performance Validation, `4.7` Feedback & Optimization |

---

## 4. Can Claude Automatically Call `/aidlc` When You Run `claude`?

Running `claude` with no arguments only opens an interactive session, so nothing starts until you submit a prompt. Once you do, you have two ways to trigger `/aidlc` automatically:

1. **Auto-invoke via `.claude/CLAUDE.md`**: In Claude Code, `/aidlc` remains model-invocable ([Issue #1626](https://github.com/awslabs/aidlc-workflows/issues/1626)), and `.claude/CLAUDE.md` is loaded into every conversation ([14-claude-features.md](https://github.com/awslabs/aidlc-workflows/blob/main/docs/reference/14-claude-features.md)). You can add a rule to `.claude/CLAUDE.md` instructing Claude to automatically invoke the `aidlc` skill whenever you ask to build, fix, or modify code. *(AI-DLC leaves this manual by default so quick ad-hoc Q&A doesn't accidentally launch a multi-stage workflow.)*
2. **Pass `/aidlc` at launch**: Start your session directly with your task from the terminal:
   ```bash
   claude '/aidlc "Build a REST API for inventory management"'
   ```

## 5. Example
https://github.com/awslabs/aidlc-workflows/blob/main/docs/guide/01-getting-started.md#5-your-first-run-in-claude-code
