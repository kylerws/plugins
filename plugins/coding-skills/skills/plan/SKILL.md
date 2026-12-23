---
identifier: "coding-skills/plan"
name: "plan"
description: "Work with the user to turn an idea or a rough set of requirements into a detailed plan doc for a code change. Use when the user asks to plan, design or scope a change, or to write a plan doc."
keywords: ["plan","plan doc","design","scope","open questions"]
visibility: "public"
---
# Plan

## Usage

Work with the user to turn an idea or a rough set of requirements into a detailed plan doc, written from the [template](references/plan-template.md). Do not change code; the finished doc goes to `decompose`.

## Setup

Copy the template to a new file, named `plan.md` unless the location has its own convention, at the first of these that applies:

1. The location the user asks for.
2. The repo's default location for plan docs, if it has one (check its agent instructions and existing docs).
3. A temporary, uncommitted file in a git-ignored scratch dir, e.g. `.agents/tmp/<topic>/` (check with `git check-ignore`; never edit `.gitignore`).

## Process

1. **Understand.** Read the idea or requirements and the code they touch. Ask the user only what you cannot find out yourself, a few questions at a time.
2. **Draft the Overview.** Write only the header and Overview: fill every `{{slot}}` with its value, and replace every `<!-- -->` comment with the text it asks for. Leave the other sections as they are in the template. Revise until the user agrees with the Goal, Current state and Scope.
3. **Draft the Requirements.** Write Requirements the same way. Revise until the user agrees with them.
4. **Draft the Design.** Write Design and Open questions the same way. Anything undecided goes under Open questions with your recommendation; do not guess.
5. **Iterate.** Tell the user what changed and what is still open, then revise from their answers. When they resolve an open question, update Requirements or Design to match and move the question to Decisions. When they defer one, move it to Follow-up work and list it under Out of scope. Never renumber or reuse an `R-`, `Q-` or `D-` ID. Repeat until no open questions remain and they approve the doc. Status is `Draft` until then, and `Accepted` once they approve.

## Output

The accepted plan doc, at the location chosen in Setup.
