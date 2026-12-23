# kylerws/plugins

Plugin marketplace for personal plugins.

## Install

Add the marketplace in Claude Code, then install the plugins you want:

```
/plugin marketplace add kylerws/plugins
/plugin install <plugin>@kylerws
```

### Try without installing

Clone the repository and load plugins for one session with `--plugin-dir`.

Point it at the `plugins/` folder to load every plugin in it:

```bash
claude --plugin-dir ./plugins
```

Or name the plugins you want. The flag is repeatable:

```bash
claude --plugin-dir ./plugins/git-skills --plugin-dir ./plugins/<other>
```

## Plugins

| Plugin | Description |
| --- | --- |
| [git-skills](plugins/git-skills) | Git workflow skills. Includes a merge-based rebase with a backup branch for undo. |
| [coding-skills](plugins/coding-skills) | Planning and execution skills. Write a plan doc with the user, decompose it into a dependency-ordered plan, then implement it with sub-agents. |

## Adding a plugin

1. Create `plugins/<name>/` with a `.claude-plugin/plugin.json`.
2. Add an entry to `.claude-plugin/marketplace.json` with `"source": "./plugins/<name>"`.
3. Add a row to the table above.

A plugin is copied on its own when installed, so it cannot use files outside its directory.
