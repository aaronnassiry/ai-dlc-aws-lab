# Reference files (fallback only)

You do not need anything in this folder unless the lab guide tells you to use it.

## `reverse-engineering/`

A known-good description of the existing TriageDesk service.

When you start the AI-DLC workflow, Kiro detects that TriageDesk is an existing
(brownfield) codebase and runs its Reverse Engineering stage to build context from the
code. That stage is the longest unattended wait in the lab.

If the guide's stated time limit passes and the stage has not finished, copy this folder
into place and tell Kiro to continue. AI-DLC skips Reverse Engineering when it finds
artifacts that already exist, so the workflow picks up at Requirements Analysis with the
context it needs.

In the Kiro terminal, run these two commands:

```
mkdir -p /awslabs/aidlc-docs/inception
```

```
cp -r /awslabs/reference/reverse-engineering /awslabs/aidlc-docs/inception/
```

`mkdir -p` succeeds silently whether or not Kiro already created the directory.

Then, in the Kiro chat:

```
The reverse engineering artifacts already exist in aidlc-docs/inception/reverse-engineering/.
Use them and continue the workflow.
```

Using the fallback costs you nothing in the lab. Every later task works the same way, and
the artifact says what matters from the run Kiro would have done: what the service is,
what it is built from, what the ticket record holds, and the fact that nothing ever
changes a ticket's status.
