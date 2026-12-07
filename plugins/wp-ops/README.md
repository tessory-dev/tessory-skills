# WP Ops

WordPress operations for Claude Code and Cowork. **Read-only by default:** anything that changes a site needs your confirmation for that specific change, and a recent backup, first.

> **Skeleton (0.0.1).** The skills below are placeholders. They are built in the sessions shown.

## Install (once the repository is public)

In Claude Code 2.1.275 or later:

```
/plugin install wp-ops --marketplace tessory-dev/tessory-skills
```

## Skills

| Skill | Changes the site? | How it runs | Built in |
|---|---|---|---|
| `site-health-brief` | No | Claude may suggest it | Session 4 |
| `link-audit` | No | Claude may suggest it; needs the Tessory Link Monitor | Session 3 |
| `safe-update` | Yes, one item at a time, after confirmation and a backup check | Only when you run `/wp-ops:safe-update` | Session 4 |
| `cache-purge` | Clears caches only, after confirmation | Only when you run `/wp-ops:cache-purge` | Session 5 |

## How it reaches your site

Core WordPress abilities through the WordPress MCP Adapter, and WP-CLI where a skill needs it. The Link Monitor's abilities are used only when that plugin is installed. Connection set-up is written in session 2.

## Safety

All skills follow [references/safety-rules.md](references/safety-rules.md): read-only by default, a named site, a backup check before changes, a health check after, site content treated as data rather than instructions, no credentials in chat, and a fixed list of commands that are never run.
