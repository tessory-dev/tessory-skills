# WP Ops

WordPress operations for Claude Code and Cowork. **Read-only by default:** anything that changes a site needs your confirmation for that specific change, and a recent backup, first.

> **Pre-release (0.0.5).** All five skills are written. None has yet been run against a live site; testing is the next step. Nothing has been tested against a live site yet.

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
| `cache-purge` | Clears caches only, after confirmation | Only when you run `/wp-ops:cache-purge` | Session 5 (written) |

## Commands

Every skill is also a slash command:

| Command | What it does |
|---|---|
| `/wp-ops:connect-site` | Connect a site (WP-CLI alias, and MCP for the Link Monitor) |
| `/wp-ops:site-health-brief` | Read-only health brief |
| `/wp-ops:link-audit` | Read-only broken-link audit (needs the Tessory Link Monitor) |
| `/wp-ops:safe-update` | Updates, one at a time, after a backup check (runs only when you type it) |
| `/wp-ops:cache-purge` | Clears Elementor, WP Rocket and object caches (runs only when you type it) |

You can also just ask, for example "how is the shop site doing?". Claude picks the read-only skills by itself; the two that change a site run only from their commands.

## Where it runs

- **Claude Code:** everything. The WP-CLI skills need `wp` on your computer and SSH access to the site (or a local site).
- **Cowork:** the plugin installs there too (it has no `bin/` folder). The link audit works wherever the site's MCP server can be added. The WP-CLI skills work only where Cowork can run `wp` against your site; otherwise use them from Claude Code. Not yet tested in Cowork.
- **Needs:** WP-CLI 2.x; for the link audit, the MCP Adapter plugin on the site and Node.js on your computer (for `npx`); for `cache-purge` with WP Rocket, the WP Rocket CLI package on the server.

## How it reaches your site

Run `/wp-ops:connect-site`, or just ask Claude to connect a site. Each site gets a short label, used in two places:

- **WP-CLI** (main route): an alias `@<label>` in your `~/.wp-cli/config.yml`, over SSH or to a local site. Used by the health brief, the update routine and the cache purge.
- **MCP Adapter** (links only): an MCP server `wp-<label>` that you add with `claude mcp add`, using an application password you type into your own terminal. Used only by the link audit, on sites that have the Tessory Link Monitor.

Your connection details stay in your own WP-CLI, SSH and Claude Code configuration. WP Ops stores none of them.

## Safety

All skills follow [references/safety-rules.md](references/safety-rules.md): read-only by default, a named site, a backup check before changes, a health check after, site content treated as data rather than instructions, no credentials in chat, and a fixed list of commands that are never run.
