# Implementation Plan: {{title}}

Implementation steps, execution order, and dependency graph for the tasks in the checklist.

References:
- [{{source design}}]({{path-or-url}})
- [Task Checklist](task-checklist.md).

Branch: `{{branch}}`

Baseline: `{{commit SHA}}`

Notes: <!-- Optional. One bullet per note for understanding this plan. -->
- {{note}}

## 1. Implementation Steps

Each row is a step: a part or a human step (`H-xx`). A stage holds the steps whose blockers are all in earlier stages. For a human step, Notes says what must happen.

<!-- Example: one row per step. Replace with the real steps. -->
| Stage | Step | State | Blocked by | Notes |
|---|---|---|---|---|
| 1 | auth.1 | not started | | |
| 1 | api.1 | not started | | |
| 1 | store | not started | | |
| 1 | export | not started | | |
| 2 | H-01 | not started | api.1 | |
| 2 | auth.2 | not started | auth.1 | |
| 2 | e2e-tests | not started | export | |
| 3 | api.2 | not started | H-01, auth.2, store | |
| 4 | integration-tests | not started | api.2 | |
| 5 | H-02 | not started | integration-tests, e2e-tests | |
| 6 | H-03 | not started | H-02 | |

States: `not started`, `in progress`, `done <hash>` (part), `done <YYYY-MM-DD HH:MM>` (human step), `blocked: <reason>`.

## 2. Execution Order

<!-- Example graph: replace with the real one. -->
```mermaid
flowchart LR
  auth_1["auth.1 refactor"] --> auth_2["auth.2 feature"]
  api_1["api.1 spike"] --> h01{{"H-01 review spike result"}}
  h01 --> api_2["api.2 main change"]
  auth_2 --> api_2
  store["store"] --> api_2
  api_2 --> itest["integration-tests"]
  export["export"] --> e2e["e2e-tests"]
  itest --> h02{{"H-02 code review"}}
  e2e --> h02
  h02 --> h03{{"H-03 staging checks"}}
```

Stages run one after another; the steps in a stage run in parallel. One sub-agent per part; human steps need none.

<!-- Example: one row per stage. Replace with the real stages. -->
| Stage | Parallel Steps | Sub-agents required |
|---|---|---|
| 1. Refactor, spike and independent modules | auth.1, api.1, store, export | 4 |
| 2. Auth feature and e2e tests | H-01, auth.2, e2e-tests | 2 |
| 3. Main change | api.2 | 1 |
| 4. Integration tests | integration-tests | 1 |
| 5. Code review | H-02 | 0 |
| 6. Staging checks | H-03 | 0 |

## 3. Open questions

Questions not answered by the original design. Each question is referenced by a unique `Q-<N>` ID. Status is `open` or `resolved <YYYY-MM-DD>`.

<!-- One row per question. -->
| ID | Question | Impact | Selected | Alternatives | Status |
|---|---|---|---|---|---|
| `Q-1` | {{question}} | {{semantic description of the impact}} | {{recommended answer}} | {{alternatives, separated by semicolons}} | open |
