# git-skills

A Claude Code plugin with git workflow skills.

## Install

In Claude Code, add the marketplace and install the plugin from it:

```
/plugin marketplace add kylerws/plugins
/plugin install git-skills@kylerws
```

To try it for one session without installing, clone the repository and point Claude Code at the plugin:

```bash
git clone https://github.com/kylerws/plugins.git
claude --plugin-dir ./plugins/plugins/git-skills
```

## Skills

### rebase

```
/git-skills:rebase [target_branch] [-b feature_branch] [-p prefix]
```

Brings a feature branch up to date with a target branch from `origin` by running `rebase.sh`. Claude also uses it when you ask to rebase or sync a branch.

This is a merge-based rebase, not `git rebase`. The script:

1. Fetches `origin`.
2. Copies the feature branch to `_backup/<feature>`.
3. Creates `_staging/<feature>` from `origin/<target>` and merges the feature branch into it.
4. Resets the feature branch to staging and deletes staging.

The feature branch ends up as `origin/<target>` plus one merge commit.

If no target is given, the skill uses the default branch of `origin`. The script refuses to start if tracked files have uncommitted changes, because it ends in `git reset --hard`. On merge conflicts the skill resolves the clear ones, asks about the rest, and can abort.

Undo a rebase:

```bash
git checkout <feature> && git reset --hard _backup/<feature>
```

The skill can also delete the leftover `_backup/*` branches. It lists them and asks before deleting.

## Using the script directly

From `plugins/git-skills/`, install it as a `git-rebase` command in `~/.local/bin`:

```bash
./install.sh        # install or update
./install.sh -u     # uninstall
```

The script and its `lib/` are copied to `~/.local/share/git-skills`, so the command keeps working if this directory moves. Rerun `install.sh` after changing the script. Set `PREFIX` to install somewhere other than `~/.local`.

```bash
git-rebase [flags] target_branch
```

Or run it from this directory without installing:

```bash
./scripts/rebase.sh [flags] target_branch
```

| Flag | Meaning |
| --- | --- |
| `-b <branch>` | Branch to rebase. Defaults to the current branch. |
| `-p <prefix>` | Prefix for the generated branches. Defaults to `_`. |
| `--continue` | Finish a rebase paused on merge conflicts, once they are resolved and staged. |
| `--abort` | Cancel a paused rebase and leave the branch unchanged. |
| `-D <pattern>` | Delete backup branches matching `<prefix>backup/<pattern>`. Asks first. |
| `-y` | With `-D`, delete without asking. Required when there is no terminal. |
| `-h` | Show help. |

On merge conflicts the script stops on `_staging/<feature>`. Resolve the files, `git add` them, and run `git-rebase --continue`, or run `git-rebase --abort` to go back.

| Exit code | Meaning |
| --- | --- |
| 0 | Success |
| 1 | Failure; see the `ERROR:` message |
| 2 | Usage error |
| 3 | Paused on merge conflicts |

Without a terminal the script never opens an editor or prompts, and prints no colour codes. `NO_COLOR=1` turns colour off on a terminal too.
