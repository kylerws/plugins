---
name: rebase
description: Bring a feature branch up to date with a target branch from origin using the bundled rebase.sh, which keeps a backup branch for undo. Use when the user asks to rebase, sync, or update their branch with master/main/another branch, to undo such a rebase, or to clean up the `_backup/*` branches it leaves behind.
argument-hint: "[target_branch] [-b feature_branch] [-p prefix]"
---

# Rebase

Arguments: `$ARGUMENTS`

The script is `${CLAUDE_PLUGIN_ROOT}/scripts/rebase.sh`. Run it from inside the user's repository. It never opens an editor or waits for input when there is no terminal.

## What the script does

It is a merge-based rebase, not `git rebase`:

1. Fetches `origin`.
2. Copies the feature branch to `_backup/<feature>` (replacing any earlier backup).
3. Creates `_staging/<feature>` from `origin/<target>` and merges the feature branch into it with the message `Rebase '<feature>' with '<target>'`.
4. Points the feature branch at staging with `git reset --hard`, then deletes staging.

The result is `origin/<target>` plus one merge commit. If the user wants a linear history or an interactive rebase, this script is the wrong tool; use plain `git rebase` instead.

## Run

```bash
"${CLAUDE_PLUGIN_ROOT}/scripts/rebase.sh" [-b feature_branch] [-p prefix] <target_branch>
```

- **Target:** use the branch named in the arguments. If none was given, read the default branch with `git symbolic-ref --short refs/remotes/origin/HEAD`. If that fails, ask.
- **Feature branch:** defaults to the current branch. Pass `-b` to rebase another one; the script checks it out and leaves you on it.
- **Prefix:** `-p` changes the `_` prefix on the backup and staging branch names.

## Exit codes

| Code | Meaning | What to do |
| --- | --- | --- |
| 0 | Rebased | Report success and the backup branch. |
| 1 | Failed | Relay the `ERROR:` line. Nothing was rebased. |
| 2 | Usage error | Fix the command. |
| 3 | Paused on merge conflicts | Resolve them, then `--continue` or `--abort`. |

**Exit 0.** Tell the user it worked, that the backup is at `_backup/<feature>`, and that `git reset --hard _backup/<feature>` undoes it. Do not push unless the user asks.

**Exit 1.** The script refuses to start when tracked files have uncommitted changes, because it ends in `git reset --hard`. Ask the user whether to commit or stash; do not stash for them unasked. Other causes: detached HEAD, a missing branch, a failed fetch, or a rebase that is already paused.

**Exit 3.** The repository is on `_staging/<feature>` in the middle of a merge, and the feature branch is untouched. The output lists the conflicted files.

1. Resolve the files whose resolution is clear from the code. Ask the user about any where both sides changed behavior and the right answer is a judgment call. Offer aborting as an option.
2. Stage each resolved file by name with `git add <file>`. Do not use `git add .`.
3. Run `"${CLAUDE_PLUGIN_ROOT}/scripts/rebase.sh" --continue`. It commits the merge and finishes the rebase. It exits 3 again if any file is still unresolved or unstaged.

To give up instead, run `"${CLAUDE_PLUGIN_ROOT}/scripts/rebase.sh" --abort`. It returns to the feature branch, unchanged, and deletes both generated branches.

If the rebase was started with `-p <prefix>`, pass the same `-p` to `--continue` and `--abort`.

## Undo a rebase

```bash
git checkout <feature> && git reset --hard _backup/<feature>
```

Confirm with the user first. This discards everything on the feature branch since the rebase.

## Clean up backup branches

`rebase.sh -D <pattern>` deletes every local branch matching `<prefix>backup/<pattern>` (an extended regex; `.` matches every backup). Without a terminal it deletes only when `-y` is passed; otherwise it lists the matches and exits 2.

1. Show the user what would be removed: `git branch --list '_backup/*'`.
2. After they confirm, run `"${CLAUDE_PLUGIN_ROOT}/scripts/rebase.sh" -y -D <pattern>`. Add `-p <prefix>` if a custom prefix is in use.
