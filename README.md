# plugins

A Claude Code plugin marketplace.

## Install

Add the marketplace in Claude Code, then install the plugins you want:

```
/plugin marketplace add kylerws/plugins
/plugin install <plugin>@kylerws
```

## Plugins

| Plugin | Description |
| --- | --- |
| [git-skills](plugins/git-skills) | Git workflow skills. Includes a merge-based rebase with a backup branch for undo. |

## Adding a plugin

1. Create `plugins/<name>/` with a `.claude-plugin/plugin.json`.
2. Add an entry to `.claude-plugin/marketplace.json` with `"source": "./plugins/<name>"`.
3. Add a row to the table above.

A plugin is copied on its own when installed, so it cannot use files outside its directory.
