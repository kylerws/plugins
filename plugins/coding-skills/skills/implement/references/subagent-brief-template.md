# Sub-agent brief template

One brief per component part. Point to the checklist; do not paste it. Fill every `{{…}}` with its value, replace every `<!-- -->` comment with the text it asks for, and delete lines that do not apply.

```text
Implement and commit one component part, "{{part ID}}: {{type(scope)}} {{subject}}".

Worktree: {{absolute path}} (branch {{branch}}, tip {{short hash}}, nothing pushed). Work only in that directory; never cd to another checkout, never push, never use bare `git stash`. {{AGENTS.md / CLAUDE.md}} at the repo root is binding: read it first.

Context files:
- {{checklist path}}: section {{N}} holds this part's scope, tasks and acceptance criteria.
- {{plan path}}: order and status.
Both plan files are outside your worktree and read-only for you; read them at these absolute paths.
- {{design doc path}}: decisions D-xx and the reuse inventory.

## Task
Implement section {{N}} item by item. {{one or two sentences on anything the section leaves implicit.}}

Facts that save you time:
- {{where the relevant code/tests already live; the test that shows the exact wire shapes.}}
- {{helpers to reuse by import, not copy.}}
- {{environment quirks: toolchain, one-apply-per-env, slow targets.}}

## Rules
- Change only this part's files: {{its Scope paths, plus its Shared files entries}}. If another file must change, stop and report.
- <!-- For test-suite components only. --> Do not change production code. If a case fails because the product behaves differently from the checklist or the design, do not bend the test and do not patch the product: finish the rest, leave that case failing or marked, and report the exact request, response and expected value.
- {{versioned artifacts rule, e.g. doc revision = merge-base revision + 1.}}
- Gate: {{the acceptance-criteria commands}} must pass on the final tree.
- Other agents may be reading or working in parallel worktrees. If a check fails with empty output, check for a concurrent process and rerun once before investigating.
- Commit once, staging explicit paths only. Subject: `{{type(scope): subject}}`; body says what it proves and what it does not. Match `git log -8` style. End the message with the repo's required attribution lines.
- Do not edit the two plan files; the orchestrator records your result after it lands your commit.

## Report back
Commit hash; each gate pass/fail with failing output quoted verbatim; each checklist box as done, or not done with a one-line gap note; every place the implementation differs from the checklist or design; anything left open. Do not start {{next part}}.
```
