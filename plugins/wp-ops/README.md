# WP Ops

WordPress operations for Claude Code and Cowork. **Read-only by default:** anything that changes a site needs your confirmation for that specific change, and a recent backup, first.

> **Pre-release (0.0.4).** `connect-site`, `site-health-brief`, `link-audit` and `safe-update` are written; `cache-purge` is a placeholder until session 5. Nothing has been tested against a live site yet.

## Install (once the repository is public)

In Claude Code 2.1.275 or later:

```
/plugin install wp-ops --marketplace tessory-dev/tessory-skills
```

## Skills

| Skill | Changes the site? | How it runs | Built in |
|---|---|---|---|
| `connect-site` | No (it can add lines to your own WP-CLI config, if you say yes) | Claude may suggest it | Session 2 (written) |
| `site-health-brief` | No | Claude may suggest it | Session 2 (written) |
| `link-audit` | No | Claude may suggest it; needs the Tessory Link Monitor | Session 3 (written) |
| `safe-update` | Yes, one item at a time, after confirmation and a backup check | Only when you run `/wp-ops:safe-update` | Session 4 (written) |
| `cache-purge` | Clears caches only, after confirmation | Only when you run `/wp-ops:cache-purge` | Session 5 |

## How it reaches your site

Run `/wp-ops:connect-site`, or just ask Claude to connect a site. Each site gets a short label, used in two places:

- **WP-CLI** (main route): an alias `@<label>` in your `~/.wp-cli/config.yml`, over SSH or to a local site. Used by the health brief, the update routine and the cache purge.
- **MCP Adapter** (links only): an MCP server `wp-<label>` that you add with `claude mcp add`, using an application password you type into your own terminal. Used only by the link audit, on sites that have the Tessory Link Monitor.

Your connection details stay in your own WP-CLI, SSH and Claude Code configuration. WP Ops stores none of them.

## Safety

All skills follow [references/safety-rules.md](references/safety-rules.md): read-only by default, a named site, a backup check before changes, a health check after, site content treated as data rather than instructions, no credentials in chat, and a fixed list of commands that are never run.
