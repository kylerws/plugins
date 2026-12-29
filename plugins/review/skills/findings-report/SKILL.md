---
identifier: "review/findings-report"
name: "findings-report"
description: "Render validated code-review findings into the standard Markdown MR review report (scope, summary, P0–P3 findings with categories, comment anchors and suggested fixes) and save it to a project-local temporary or untracked file with a fixed filename pattern. Use standalone or as the output stage of multi-agent-review."
keywords: ["code review","findings","report","MR","markdown"]
visibility: "public"
---
# Findings Report

## Scope
This skill turns an already-validated set of review findings into exactly one Markdown report. It does not review code or decide what counts as a finding — the caller owns that. It does assign each finding a category while rendering (see Categories). Apart from writing the single report file, it is read-only: do not edit source, tests, documentation, or tooling; do not publish MR comments; do not create other files, patches, or publications.

## Inputs
Required:
- Repository root, checked out at the pinned head (used to validate anchors and to locate the report).
- Review branch, base branch, actual diff base commit, and head commit.
- Areas reviewed (for example: production code, tests, tooling, documentation).
- Short summary bullets: the primary change, other important changes, and behavioral or operational impact.
- Findings, each with: severity, concise title, comment anchor (`<repo-relative-path>:<line>`), issue description bullets, suggested-fix steps, and an optional short code snippet in the repository's language. An empty list is valid.

Optional:
- MR/PR URL, if one was provided.
- Previous report of the same review, whose issue IDs must be kept (see Issue IDs).

If a required input is missing, ask for it; when invoked by an automated coordinator, fail with a precise error. Never invent values.

## Severity Scale
- `P0` — blocking correctness, security, or data loss.
- `P1` — major correctness, security, or behavioral regression, or an immediate maintainability burden.
- `P2` — important issue.
- `P3` — minor issue.

Any unresolved `P0`, `P1`, or `P2` finding blocks review approval/acceptance; `P3` is non-blocking advisory. Always produce the report, whatever the severities.

## Categories
The agent running this skill assigns exactly one category to every finding while generating the report; callers do not supply it. Use only these values:
- `correctness` — logic errors, data integrity, error handling, retries, rollback, resource leaks, and compatibility breaks.
- `security` — authentication or authorization gaps, injection, secret exposure, and unsafe input handling.
- `concurrency` — races, deadlocks, cancellation, ordering, and state shared between concurrent sessions or calls.
- `performance` — results are correct but cost is wrong: slow algorithms, N+1 queries, unbounded memory or work, hot-path waste.
- `requirements` — the code works as written but is missing, alters, or adds behavior relative to the spec or existing contracts.
- `maintainability` — complexity, duplication, coupling, abstraction boundaries, testability, and missing or weak tests.
- `readability` — naming, clarity, structure, and style consistency.
- `documentation` — stale, incorrect, incomplete, or misleading docs and comments.

Choose by root cause, not by symptom or by which reviewer reported it. When more than one fits, pick the most specific: `security` and `concurrency` take precedence over `correctness`. Category does not affect severity or ordering.

## Issue IDs
An issue ID (`ISSUE-<nn>`) names one finding for the life of the review. It is not a position. Never renumber an ID, including when findings are added, removed, or re-ordered.
- Before assigning IDs, look for a previous report: the one the caller supplied, otherwise the latest `review-<safe-branch>-*.md` for this review branch in the output directory, at any head.
- A finding with the same root cause as one in the previous report keeps its ID, even if its severity, category, title, or anchor changed.
- A new finding takes the next number after `Highest issue ID` in the previous report's Scope. With no previous report, start at `ISSUE-01` in severity order.
- A removed finding retires its ID. Leave the gap and never give the ID to another finding. A finding that returns takes its old ID if an earlier report still shows it.
- Set Scope's `Highest issue ID` to the highest ID ever assigned in this review, including retired ones (`none` if no ID was ever assigned).

## Rendering Rules
1. Use the raw template in `references/report-template.md`. Do not include Usage Notes or other meta-commentary in the generated report.
2. Order findings from `P0` to `P3`, and by ID within a severity. Assign IDs as described in Issue IDs; they may appear out of sequence or with gaps. Do not add a separate list number to headings. Render each finding heading as `[<severity>] ISSUE-<nn> (<category>): <title>`, for example `### [P1] ISSUE-01 (security): Token logged in plaintext`.
3. In Scope, set "Critical correctness bugs found" to `none`, or the count plus a short summary.
4. Validate every comment anchor against the pinned head: the path must exist and the line must be in range. Write each anchor link as the path from the report's directory to the file, then `#L<line>` (for example `../src/app.go#L42` when the report is one directory below the repository root).
5. Write each suggested-fix snippet in the repository's actual language; omit the code block when there is no meaningful snippet.
6. For no findings, replace the `Findings and Suggested Fixes` section with this actual Markdown, not literal `\n` text:
   - `## Findings and Suggested Fixes`
   - `- No supported findings were identified in the reviewed diff.`
7. If an MR/PR URL was provided, put it in the Scope `MR` line as a Markdown link; otherwise remove that line.
8. For genuine missing evidence, append a `## Missing Evidence` section naming the area, reason, and limitation of each item. Never turn missing evidence into a speculative finding.

## Output Location
Save exactly one report.

**Filename (required):** `review-<safe-branch>-<short-head>.md`
- `<safe-branch>`: the review branch name sanitized for a filename (replace `/` and other unsafe characters with `-`).
- `<short-head>`: the abbreviated head commit.
- If the file already exists, create a non-clobbering variant (for example `-2`, `-3`) instead of overwriting.

**Directory (recommended):** a project-local location that is temporary or untracked, so the report is not committed by accident.
- Use a directory the user or caller specified, if any.
- Otherwise prefer a directory the repository already ignores (check with `git check-ignore`), such as an existing scratch or `tmp/` folder. If none exists, an untracked path inside the project is acceptable.
- Do not edit `.gitignore` or other repository files to make the location ignored, and do not stage the report.
- State the chosen path in the result.

## Validation Before Finishing
- The file exists at the reported path, follows the filename pattern, is the only file created, and is not staged.
- Every anchor link resolves from the report's directory.
- Scope names the exact base branch, diff base commit, review branch, and head commit, and links the MR/PR when one was provided.
- Issue IDs are unique, match the previous report for carried-over findings, and none exceeds `Highest issue ID`.
- Every finding has a severity from the scale, exactly one category from the Categories list shown in its heading, a validated anchor, an issue description, and a suggested fix.
- No template placeholders (`<...>`) remain, and there is no meta-commentary.
- The no-findings and missing-evidence cases follow the Rendering Rules exactly.

## Use From Another Skill
If the coordinator that writes the report cannot load skills itself (for example, a CODEX coding thread), the caller must forward this skill's Severity Scale, Categories, Issue IDs, Rendering Rules, Output Location, and Validation Before Finishing sections, plus the full raw content of `references/report-template.md`, verbatim into that coordinator's prompt.
