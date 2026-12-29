# MR Review: <review branch>

## Scope

- MR: [<MR/PR URL>](<MR/PR URL>)
- Compared `<base branch>` (`<base commit>`) with `<review branch>` at `<head commit>`.
- Reviewed `<areas reviewed: production code, tests, tooling, documentation>`.
- Findings: `<count>`.
- Highest issue ID: `<ISSUE-nn|none>`.

## Summary

- `<simple summary of the primary change>`
- `<simple summary of another important change>`
- `<behavioral or operational impact>`

## Findings and Suggested Fixes

### [`<P0|P1|P2|P3>`] ISSUE-`<nn>` (`<correctness|security|concurrency|performance|requirements|maintainability|readability|documentation>`): `<Concise issue title>`

**Comment anchor:** [`<path>:<line>`](<path-from-report-dir>#L<line>)

**Issue description**

- `<What the code currently does>`
- `<Why this creates a correctness, maintainability, or complexity risk>`
- `<Relevant supporting evidence or affected callers>`

**Suggested fix**

1. `<Primary fix at the root cause>`
2. `<Required caller, test, or documentation updates>`
3. `<Regression test or validation to add>`

```go
// Replace with a short suggested fix in the repository's actual language.
```
