---
identifier: "review/multi-agent-review"
name: "multi-agent-review"
description: "Runtime-agnostic exact-diff code review: pins a base/head snapshot, runs five focused reviewer sub-agents grounded in the change's spec and the repo's documented standards, and synthesizes one Markdown report via findings-report. Works in any agent runtime that can start sub-agents."
keywords: ["code review","MR","multi-agent","diff review","sub-agents"]
visibility: "public"
---
# Multi-Agent Review

## Scope
This skill reviews an exact diff with five focused reviewer sub-agents and synthesizes their results into one Markdown report. It runs in any agent runtime that can start sub-agents and has no setup prerequisite; the agent running this skill is the coordinator. Report format, severity scale, and file output are owned by the `findings-report` skill.

It is read-only: do not edit source, tests, documentation, or tooling; do not publish MR comments; do not create, approve, merge, or retry MRs; do not configure CI; do not toggle skills.

## Inputs
- What to review, as one of:
  - an MR/PR URL;
  - a local repository checkout plus a comparison target (branch, tag, or commit) to compare `HEAD` against;
  - a pinned snapshot supplied by a caller (repository root, review branch, target branch, target tip, head, actual diff base).
- Optional spec location: a document path, issue/ticket link, or pasted requirements.
- Optional reviewer executor/model from the caller. If supplied, use exactly that for every reviewer; never substitute.

## Runtime Requirements
- Read access to a checkout of the repository at the pinned head.
- The ability to start sub-agents, each with a fresh context. Run the five reviewers in parallel when the runtime allows it; sequential runs are acceptable. Running several focuses in one shared context is not acceptable: fail and name the missing capability instead.

## Ordered Execution
1. Pin the snapshot.
2. Resolve the Grounding Sources at the pinned head.
3. Start the five reviewers.
4. Synthesize.
5. Produce the report with `findings-report`.

## 1. Pin the Snapshot
1. If a caller supplied a pinned snapshot, use it as-is.
2. Otherwise resolve the repository, review branch, target branch, target tip, head, and actual diff base. For an MR/PR URL, resolve its metadata with whatever MR tooling the runtime provides. For a local checkout, use `git rev-parse` on `HEAD` and the target.
3. The actual diff base is normally the merge base of target and head (`git merge-base <target> <head>`), not automatically the target tip.
4. If no comparison target is known, ask for it. Fail only if essential metadata cannot be resolved.
5. Confirm the checkout's `HEAD` equals the pinned head. Never switch a checkout that may be shared; if it is not at the pinned head, use an isolated worktree when the runtime provides one, otherwise stop and ask.
6. Freeze the diff once: `git diff <diff-base>..<head>` and `git log --oneline <diff-base>..<head>`, using commit SHAs, not branch names. Fail here if a ref does not resolve or the diff is empty, before any reviewer starts.

## 2. Grounding Sources
Resolve both sources before any reviewer starts, so reviewers judge against documented intent and rules instead of guessing.

### Spec (for reviewer 4)
Look for the originating spec in this order and use every source found:
1. A spec location the user or caller supplied.
2. The MR/PR title and description.
3. Issue or ticket references in the MR description and commit messages (for example `#123`, `Closes #45`, Meego links), fetched with the tools the runtime provides.
4. Spec documents in the repository at the pinned head (for example under `docs/` or `specs/`) matching the branch name or feature.

If nothing is found, ask where the spec is. If there is none, reviewer 4 still reviews against existing contracts and records "no spec available" as Missing Evidence; this is never a clean pass for requirements.

Reviewers may not be able to fetch external sources, so forward the full spec contents (not only links) into reviewer 4's prompt.

### Standards (for reviewers 2 and 3)
Search the repository at the pinned head for every file that documents how code should be written: `CODING_STANDARDS.md` and `CONTRIBUTING.md` whenever they exist, `AGENTS.md`, `CLAUDE.md`, style guides under `docs/`, and lint/format configuration.
- A documented repo standard always overrides generic judgement: when the repo endorses something a reviewer would otherwise flag, do not flag it.
- Forward the list of standards files to reviewers 2 and 3; they read them from the checkout at the pinned head.
- If no standards are documented, reviewers 2 and 3 fall back to general judgement and note "no documented standards" in their limitations.

## 3. Five Reviewers
Launch exactly five reviewers. Each starts with a fresh context and cannot rely on loading skills, so its prompt must be self-contained:
- the pinned snapshot, the frozen diff command, and the commit list;
- its single focus below, plus the Grounding Sources it needs;
- an instruction to inspect every changed file and hunk in the frozen diff through that focus and to return coverage evidence matched to the frozen diff;
- an instruction to return explicit findings, an explicit no-findings result, or limitations.

Focuses:
1. **Critical correctness and security** — logic errors, data integrity, security, concurrency, cancellation, retries, rollback, resource lifecycle, and upgrade/compatibility regressions.
2. **Complexity and maintainability** — complexity, abstraction boundaries, duplication, hidden coupling, error handling, and testability, judged against the documented standards.
3. **Style and readability** — clarity, naming, structure, and consistency when they materially affect maintainability, judged against the documented standards.
4. **Product requirement regressions** — missing, altered, or unintended behavior relative to the resolved spec and existing contracts.
5. **Documentation accuracy** — stale, incorrect, incomplete, or misleading public behavior descriptions.

All five must finish successfully before synthesis. A failed, incomplete, or evidence-starved reviewer never means “none”.

## 4. Synthesis
- Validate every claim against the pinned head and actual diff base.
- Verify each reviewer returned coverage evidence matched to the frozen diff. Follow up any omitted file or hunk before synthesis; unresolved coverage cannot be represented as a completed or clean review.
- Deduplicate by root cause and preserve the strongest evidence.
- Assign proportionate severity using the `findings-report` Severity Scale (`P0`–`P3`; unresolved `P0`–`P2` block approval). Always produce the Markdown report of findings.
- Require concrete evidence and plausible demonstrated impact appropriate to the focus. Use an executable failure path when applicable to correctness or security; do not require docs, style, or complexity findings to be executable.
- Reject unsupported assertions and speculative concerns that lack appropriate focus-specific evidence or impact.
- Validate each comment anchor against the pinned head.
- Record genuine missing evidence separately; do not turn it into a speculative finding.
- If no supported findings exist, report that honestly rather than inventing issues.
- Report only observed check results if available. Do not configure or initiate unrelated CI.

## 5. Output
- Render and save the report with the `findings-report` skill. If this runtime cannot load skills, the caller must have forwarded findings-report's Severity Scale, Categories, Issue IDs, Rendering Rules, Output Location, and Validation Before Finishing sections plus its raw template; follow those verbatim.
- Supply findings-report's inputs from the pinned snapshot and synthesis: repository root at the pinned head, the MR/PR URL if one was provided, review branch, base branch, actual diff base, head, areas reviewed, summary bullets, the deduplicated findings, and any genuine missing evidence.
- Validate the report with findings-report's Validation Before Finishing checklist before returning its path.
- Do not create other files, patches, comments, or publications.
