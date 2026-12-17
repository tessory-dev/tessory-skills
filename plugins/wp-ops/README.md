# WP Ops

WordPress operations for Claude Code and Cowork. **Read-only by default:** anything that changes a site needs your confirmation for that specific change, and a recent backup, first.

> **Release candidate (0.1.0-rc.3).** All five skills are written, with a plain-SSH route and guard hooks, and have had a first security review and a first live run on a staging site (8 Dec 2026). Eval cases and live checks are in `evals/` and the repository's `tests/live/`. The link audit waits for a dedicated Link Monitor MCP server on sites where another plugin has taken over the MCP Adapter's default server. Not yet tested in Cowork.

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

- **Claude Code:** everything. Tested on Windows 11 (Git Bash) against a Hostinger site over SSH, 8 Dec 2026. The WP-CLI skills need SSH access to a server that has WP-CLI (nothing to install on your computer, Windows included), or `wp` on your computer for a local site or an `@alias`.
- **Cowork:** the plugin installs there too (it has no `bin/` folder). The link audit works wherever the site's MCP server can be added. The WP-CLI skills work only where Cowork can run `wp` against your site; otherwise use them from Claude Code. Not yet tested in Cowork.
- **Needs:** WP-CLI 2.x on the server (SSH route) or on your computer (alias route); for the link audit, the MCP Adapter plugin on the site (and Node.js on your computer only for the HTTP route); for `cache-purge` with WP Rocket, the WP Rocket CLI package on the server.

## How it reaches your site

Run `/wp-ops:connect-site`, or just ask Claude to connect a site. Each site gets a short label, used in two places:

- **WP-CLI** (health brief, update routine, cache purge), by one of two routes:
  - **SSH:** Claude runs the server's own WP-CLI over SSH, with the PHP version your site runs on, so plugins that need a newer PHP than the host's WP-CLI default still load. The site's address, server folder and PHP binary go in `~/.wp-ops/sites.json` on your computer, after you say yes.
  - **Alias:** an `@<label>` alias in your `~/.wp-cli/config.yml`, when WP-CLI is on your computer.
- **MCP Adapter** (link audit only, on sites with the Tessory Link Monitor): an MCP server `wp-<label>` that you add with `claude mcp add`. Over SSH it runs the MCP Adapter's own WP-CLI server, with no application password; without SSH, it uses an application password you type into your own terminal.

Your connection details stay in your own SSH, WP-CLI and Claude Code configuration and in `~/.wp-ops/sites.json`. None of them is a secret, and WP Ops stores none of them in the plugin. See [references/routes.md](references/routes.md).

## Safety

All skills follow [references/safety-rules.md](references/safety-rules.md): read-only by default, a named site, WP-CLI only with the site's own PHP, a backup check before changes, a health check after, site content treated as data rather than instructions, no credentials in chat, and a fixed list of commands that are never run.

In Claude Code, three hooks back those rules up while WP Ops is enabled:

- `hooks/context.sh` adds a short summary of the safety rules to Claude's context when your message looks like WordPress work (WordPress words, a `wp` command, or one of your site labels), so the rules apply even when no WP Ops skill is loaded. It adds nothing to other messages. `WP_OPS_CONTEXT=off` in Claude Code's environment switches it off.

The two **guard hooks**:

- `hooks/guard.sh` refuses, in any shell command Claude runs and by either route: WP-CLI wrapped in variables or shell functions, `wp db`, `wp eval`, `eval-file`, `shell`, `--exec` and `--require`, `wp search-replace`, `wp user` changes, plugin and theme deletion, installs from a URL or zip, `wp core download --force`, `wp config` listing, changes and secrets, `wp option list` and option changes, `wp package install`, `wp cli update`, `wp super-admin`, `wp site empty`, reading `wp-config.php` or `~/.claude.json`, and `claude mcp get`.
- `hooks/abilities.sh` lets a site's MCP server (`wp-<label>`) offer Claude only the MCP Adapter's discovery tools and the Link Monitor's two read-only abilities; every other tool on it (such as the admin-only tools some hosting plugins add) is refused.

You can still run any of those yourself, in your own terminal. To switch the guards off for one session, start Claude Code with `WP_OPS_GUARD=off` in its environment (in PowerShell: `$env:WP_OPS_GUARD='off'; claude`, which lasts until you close that window). Each skill's preflight checks that the guard is active and says so.

The guards catch mistakes; they are not a sandbox. Claude Code's own permission prompt is the other check before anything runs, so do not add a blanket allow rule such as `Bash(ssh:*)` for WP Ops sites.
