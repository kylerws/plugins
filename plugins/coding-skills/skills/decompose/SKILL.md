---
identifier: "coding-skills/decompose"
name: "decompose"
description: "Decompose a design doc or plan into a task list for each module that needs changes, order the tasks by dependency into a DAG implementation plan whose independent parts run in parallel, and surface the open questions the plan does not answer. Execution is the separate implement skill. Use when the user asks to decompose, break down, task out, or plan the implementation of a design doc, proposal, RFC or plan."
keywords: ["decompose","task checklist","implementation plan","DAG","dependency order","parallel","module","breakdown","open questions"]
visibility: "public"
---
# Decompose

Turn a design into an implementation plan in five steps:

1. Read the design
2. Identify required changes
3. Create the task list for each module
4. Build the dependency DAG
5. Surface open questions

Do not change code; execution is the `implement` skill's job.

**Output:** two files in a project-local, git-ignored scratch dir (check with `git check-ignore`; never edit `.gitignore`), e.g. `.agents/tmp/<topic>/`, or wherever the user says.

| File | Holds | Template |
|---|---|---|
| `task-checklist.md` | **What** each part changes and what proves it done: modules, shared files, tasks, verification | [task checklist](references/task-checklist-template.md) |
| `implementation-plan.md` | **When**: steps and status, DAG, stages, open questions | [implementation plan](references/implementation-plan-template.md) |

Each fact lives in one file. Tasks are ticked in the checklist; status is kept in the plan. Both headers link the design and the other file, and record the baseline: the commit SHA the plan was written against. In the templates, fill every `{{slot}}` with its value, replace the example rows, and replace every `<!-- -->` comment with the text it asks for.

## 1. Read the design

- Fetch the design (file or URL). If several exist, ask which one is authoritative.
- If the design is a plan doc from the `plan` skill, its header `Status` (`Draft`, `Accepted`, `In Progress`, `Done`) is that doc's own lifecycle, separate from the step states and question statuses in `implementation-plan.md`. Expect `Accepted`; if it is `Draft`, tell the user and ask whether to continue. Do not change it.
- Read the repo documentation and rules for code changes, checks, testing and documentation.
- Identify the design elements: components, modules, and other items affected by the design.
- Note any gaps, contradictions or improvements and save them as open questions (step 5). Do not silently make changes to the design.

## 2. Identify required changes

2.1. **Find the code to change.** For each design element, dispatch sub-agents to research the code. Ask sub-agents to identify:
1. Code anchors (`path:line`, symbol, config key)
2. Any existing code or mechanisms that can be reused, including external libraries, frameworks or SDKs.
3. Upstream callers that break when an interface changes
4. Files no module owns (lockfiles, changelog, generated contracts).

2.2. **Group the changes by module boundaries.** Use the repo's own boundaries: module map, `CODEOWNERS`, top-level packages or services. Test suites and CI are modules too. Name each module, list the paths it owns, and assign each change to the module that owns its path. Changes to unowned files go with the module whose change needs them.

2.3. **Classify each unknown:**

- **The code answers it:** a verification item (`V-xx`, test env `code`) with the evidence (`path:line`, version).
- **Needs an experiment:** a spike task with an exit decision (what must hold, and what happens to dependent work if it does not).
- **Owned by an external owner:** a human step (`H-xx`, step 4) to request it or confirm it has landed.
- **The user must decide:** an open question (step 5).

## 3. Create the task list for each module

In the checklist, list every module in the **Modules** table: the paths it owns, its parts, and where its tasks are.

**Split modules into parts.** A module's tasks form one part, named after the module. Split into `<module>.1`, `<module>.2`, … only when some of its tasks must land before another module's work and others after (or a refactor or spike must come first). Parts are, by default, one commit each. A part with more than ~15 tasks, or one that cannot be verified alone, should be split or merged into its consumer.

**Write one block per part:**

- **Scope:** the paths the part may edit.
- **Goal:** what the part builds, in one or two sentences.
- **Acceptance criteria:** the expected behaviour, and the exact check, test and lint commands with their expected results.
- **Exit decision** (spikes only): what must hold, and what happens to dependent parts if it does not.
- **Changes:** checkboxes, each one concrete change at one anchor: what changes, the rule it follows, where its values come from. Docs go with the change they describe, and so do the changes the part needs outside its module.
- **Tests:** checkboxes too, naming the cases: the main scenario plus the failures that matter (authorization denial, conflicts, retries), representative rather than exhaustive.

List in the **Shared files** table every file edited by a part whose module does not own it, or by more than one part, with how the overlap is resolved: an edge in the graph, a single agent for both parts, or a trivial merge for append-only files.

Then fill the checklist's **Verification** section: one `V-xx` row per fact to confirm or case to prove, each with its test env (`code`, `unit`, `integration`, `staging`, `manual`), how to run it and an exact pass condition. The agent runs every row it can; a row it cannot run (no access, needs a person's judgement) is covered by a human step. Describe each test env once, and state what a pass does not prove.

## 4. Build the dependency DAG

- **Nodes:** the parts from step 3, plus human steps. Each is one step: a row in the plan's Implementation Steps table.
- **Human steps (`H-xx`):** points where a person must act or review: confirm a spike result, review the code, run verification the agent cannot run, file an external request or confirm that work owned by an external owner has landed. The Notes column says what must happen.
- **Edges:** add `A → B` ("A lands before B starts") when B:
  - uses something A adds;
  - is built on A's spike result;
  - edits a file A also edits, except append-only files such as a changelog;
  - waits on a human step.
- **Stages:** sort the steps into stages: a stage holds the steps whose blockers are all in earlier stages. Stages run one after another and the steps in a stage run in parallel, so its parts must touch disjoint files. Name each stage and count the sub-agents it needs: one per part, none for a human step. A check that needs a later part to be live is a Verification row, not an edge.
- **Check, then write:** no cycles; every part appears in both files; no two parts in a stage share a file; no stage holds a step together with one of its blockers; the stage table matches the graph. Write the plan from the template: the Implementation Steps table (one row per part and human step, with its stage, state and what blocks it), the Mermaid graph and the stage table. States: `not started`, `in progress`, `done <hash>` for a part, `done <timestamp>` for a human step, `blocked: <reason>`. Use absolute dates.

## 5. Surface open questions

Re-read the design against the two files and list every question they do not answer. Look for:

- decisions found in step 2, and gaps or contradictions you did not adopt a fix for;
- assumptions the plan makes that the design does not state (defaults, limits, naming, error behavior);
- missing behavior a task needs: failures and retries, authorization, migration of existing data, compatibility, rollout and rollback, monitoring;
- loose ends: unverified facts with no way to check them, human steps with no owner, spikes with no fallback.

Drop anything the design, the code or the plan already answers. Record each remaining question in the plan's **Open questions** table as `Q-<N>`: the question, its impact, your recommended answer under Selected (the plan assumes it until the user decides), the alternatives, and status `open`. If a part cannot start without the answer, mark it `blocked: Q-<N>` in the plan. **Describe only the behavioural impact; Focus on WHAT will happen vs. how it will happen**.

Then report to the user:

1. Where the two files are.
2. The number of modules, parts and stages, the DAG, and the human steps.
3. **Open questions**, blocking ones first, each with what it blocks and your recommended answer, or "No open questions". Ask the user to answer them before running `implement`.

When the user answers a question, record the answer under Selected, set its status to `resolved <date>`, revise the parts it affects in both files, and clear their `blocked: Q-<N>`.
