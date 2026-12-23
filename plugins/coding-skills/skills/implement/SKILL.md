---
identifier: "coding-skills/implement"
name: "implement"
description: "Execute an implementation plan produced by the decompose skill (task-checklist.md + implementation-plan.md): run the plan stage by stage, one sub-agent per part, the parts of a stage in parallel worktrees; review each report, land the commits, hand human steps to the user, keep both plan files current, and stop on failed gates or design deviations. Use when the user asks to implement, execute, run or resume a decomposed plan, or to start the next stage of one."
keywords: ["implement","execute plan","stages","DAG","sub-agents","parallel","worktree","orchestrate","resume","landing"]
visibility: "public"
---
# Implement

Execute a plan written by the `decompose` skill: `task-checklist.md` (modules, shared files, each part's scope, tasks and acceptance criteria, verification) and `implementation-plan.md` (steps and status, DAG, stages, open questions). The two files are the only state, so any session can resume from them. A part's **gate** is the set of commands in its acceptance criteria. If there is no plan yet, use `decompose` first.

You orchestrate: brief, dispatch, review, land and record. Sub-agents implement, one per part, and only report; you alone edit the two plan files. Design changes, accepted deviations, external requests, pushing and history rewrites are the user's decisions.

## Workflow

The plan's stage table drives the loop. Stages run one after another; the steps in a stage (parts and human steps) run in parallel. After step 1, repeat steps 2–6 for each stage in order until every stage is done. To start or resume, begin at step 1.

1. **Load.** Read the repository rules (`AGENTS.md` / `CLAUDE.md`), both plan files and the design. Work on the plan's branch, never the default branch. For each part marked `done <hash>`, confirm the commit is on the branch and fix the Implementation Steps table if not. If the branch has commits since the baseline that the plan did not make, re-check the anchors of the parts not yet started. Raise the open questions that block the next stage.
2. **Pick.** Take the first stage that has a step not yet `done`. It can start when every earlier stage is done, everything in its steps' "Blocked by" column is done (for a spike, its exit decision has passed), and every `Q-<N>` they depend on is answered. If two parts in the stage turn out to share a file, run them one after the other and fix the plan.
3. **Dispatch.** Start every part in the stage at once. Brief each from the [sub-agent brief](references/subagent-brief-template.md), pointing to its checklist section rather than pasting it. Run each part in its own worktree on a local scratch branch cut from the current branch tip (`isolation: "worktree"` where available); a part alone in its stage may work directly on the branch. Scratch branches are never pushed. Mark each `in progress`. Hand over the stage's human steps at the same time (see below).
4. **Review.** Accept a report only if:
   - the gate output is included;
   - `git diff --name-only <base>..<commit>` stays inside the part's scope and its shared files;
   - it accounts for every checklist box: done, or a one-line gap note;
   - every deviation from the checklist or design is listed. A deviation is recorded as **awaiting the user's decision** and changes nothing until accepted.
5. **Land.** Cherry-pick the accepted commits onto the branch one at a time. Rerun a part's gate on the tip if another part landed since its run. Regenerate generated files instead of merging them. Fixes found in review land as `fixup! <subject>` commits; squash them only with the user's approval.
6. **Record.** For each landed part, tick its checklist boxes (leave a real gap unticked with a one-line note) and set it to `done <hash>`, using the hash on the branch after the cherry-pick. Record exit decisions and other decisions with their dates. When every step in the stage is done, report to the user (parts landed, gates, human steps confirmed, deviations awaiting a decision) and return to step 2.

**Human steps.** Hand the step to the user with what to review or do and what it blocks, then wait for their confirmation. On confirmation, set it to `done <YYYY-MM-DD HH:MM>`. Parts in the same stage keep running meanwhile.

**Answered questions.** When the user answers a `Q-<N>`, record the answer under Selected, set its status to `resolved <date>`, revise the parts it affects in both files, and clear their `blocked: Q-<N>`.

## Stop and ask

Stop the affected part and every step downstream of it (follow "Blocked by"), report, and ask when:

- a gate fails twice after fixes;
- a spike's exit decision fails;
- a sub-agent finds the design wrong or contradicting the code;
- a part needs a file that another unfinished part owns;
- a test part finds the product behaving differently from the checklist. Never let a test part change production code or bend a test to pass.

The rest of its stage keeps running. In later stages, start only the steps that are not downstream of it. Plan fixes that change no design semantics (add an edge, move a shared file, split a part, move a part to another stage) need no approval; date them in the plan.

Never push, open or update MRs, contact external owners, accept a deviation silently, edit the design to match the code, mark a part `done` without its gate output, or mark a human step `done` without the user's confirmation.

## Finish

When every part is `done` (stages with only human steps may remain): update the branch from its base, run every Verification row you can on the final tip and record each result in its Status column, draft the change description from the repository template, and ask before pushing. Hand the rows you cannot run to the user at the human step that covers them, and record the result they report in the same column.
