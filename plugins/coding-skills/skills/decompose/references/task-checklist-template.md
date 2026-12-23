# Task Checklist: {{title}}

References:
- [{{source design}}]({{path-or-url}})
- [Implementation Plan](implementation-plan.md)

Baseline: `{{commit SHA}}`

Notes: <!-- Optional. One bullet per note for understanding this checklist. -->
- {{note}}

## 1. Modules

Catalog of all modules with required changes; implementation order is outlined in the implementation plan.

<!-- One row per module; test suites are modules too. A module that is not split has one part, named after it. -->
| Module | Owns | Parts | Tasks |
|---|---|---|---|
| `{{module}}` | `{{path}}/**` | `{{module}}.1`, `{{module}}.2` | §3.1 |

Notes for every part:

<!-- One bullet per note. Only facts that change how tasks or checks run: toolchain, environment, files that must stay unchanged. -->
- {{note}}

## 2. Shared files

Files edited by a part of a module that does not own them, or by more than one part. Each is resolved by an edge in the graph, a single agent for both parts, or a trivial merge for append-only files.

<!-- One row per shared file. -->
| File | Owner | Edited by | Resolution |
|---|---|---|---|
| `{{path}}` | {{owning module, or –}} | {{parts}} | {{edge A → B, single editor, or trivial merge}} |

## 3. Tasks

<!-- Repeat this section for each module. -->
### 3.1. `{{module}}`

<!-- Repeat this block for each part of the module. -->
#### `{{part}}`: {{purpose}}

Scope: `{{paths}}`.

Goal: {{what will be built in this part, in one or two sentences}}.

Acceptance criteria:
- {{expected behaviour}}
- {{check/test/lint command}}: {{expected result}}

Exit decision (spikes only): {{results that must hold, and what happens to dependent parts if one fails}}.

Changes:

- [ ] `{{path}}:{{line}}` (`{{symbol}}`): {{change description}}. {{constraint on ordering or behavior, if any}}.

Tests:

- [ ] {{main scenario}}: {{observable result}}.

## 4. Verification

Everything that must be confirmed: facts the plan depends on, and the cases that prove the change works. The agent runs every row it can; a human step covers the rest.

Test envs:

- `code`: read the source at the version in use.
- `unit` / `integration`: {{command; what runs, what is faked and how}}.
- `staging`: {{what is deployed; prerequisites and how to confirm them before the run}}.
- `manual`: a person checks it and records the evidence.

<!-- One row per fact or case. The four rows show one of each test env. -->
| ID | Verifies | Test env | How | Pass when | Status |
|---|---|---|---|---|---|
| V-01 | {{fact the plan relies on}} | code | {{where to look}} | {{expected fact}} | passed {{YYYY-MM-DD}}: `{{path}}:{{line}}` @ {{version}} |
| V-02 | {{main scenario}} | integration | {{setup and action}} | {{exact observable result}} | open |
| V-03 | {{consequential failure}} | staging | {{setup and action}} | {{exact result, including what must not happen}} | open |
| V-04 | {{dashboard, real client, second identity}} | manual | {{steps}} | {{evidence to record}} | open |

Does not prove: {{gap}}: {{covered by V-xx or another check, or not covered}}.

