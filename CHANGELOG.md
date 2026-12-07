# Changelog

## wp-ops

### 0.0.6 — the plain-SSH route and the guard hook (8 Dec 2026, Ops pack session 6)

- New `references/routes.md`: every `wp @<label> …` in the skills runs by the site's route. The new **SSH route** runs the server's own WP-CLI over SSH (`ssh -o BatchMode=yes <host> "cd <path> && <php> -d display_errors=stderr <wp-cli> …"`), so nothing has to be installed on the user's computer (Windows included). WP-CLI runs with the **same PHP as the site** (hosts often default WP-CLI to an older PHP, and plugins needing a newer one then fail), and PHP notices go to standard error so JSON output stays clean. A preflight per session checks the PHP version and the site address. Site details (no secrets) live in the user's `~/.wp-ops/sites.json`, written by `connect-site` only after a yes. Every value that goes into a command is checked against a strict character set first.
- `connect-site` rewritten around the two routes: read-only checks for SSH, the WordPress folder, WP-CLI on the server and the PHP binary matching the site's version (from the hosting panel, never the server default); MCP for the link audit **over SSH first** (`wp mcp-adapter serve` through SSH: no application password, no Node.js), HTTP as the fallback; installing the MCP Adapter and creating the Claude user are left to the user. Windows note: use the Windows OpenSSH program if Git Bash's `ssh` cannot use the agent.
- `site-health-brief`, `safe-update`, `cache-purge` and `link-audit` use the shared routes and preflight; `safe-update` never updates under a PHP version different from the site's.
- New **guard hook** (`hooks/guard.sh`, PreToolUse on Bash and PowerShell): refuses safety rule 7's WP-CLI commands in any shell command, by either route; switched off only by `WP_OPS_GUARD=off` in Claude Code's environment. 47 tests in `tests/guard-test.sh`, run in CI.
- Safety rules: `wp db` in full, `wp plugin uninstall` and raw SQL in rule 7; the preflight, the value checks and the hook added.

### 0.0.5 — the cache purge, commands and where it runs (7 Dec 2026, Ops pack session 5)

- `cache-purge` written (user-invoked only): detects Elementor, WP Rocket, the WP Rocket CLI package and the object cache (read-only); an agreed plan in order (Elementor `flush-css`, then WP Rocket `clean --confirm` and `preload`, then `cache flush`), with warnings for a missing WP Rocket CLI package, a shared object cache, and CDN or host caches it cannot reach; one step at a time; page checks after. No settings changes and no installs.
- README: the five slash commands, and where the pack runs (Claude Code, Cowork) and what it needs.
- All five skills now written; live testing comes next.

### 0.0.4 — the safe update routine (7 Dec 2026, Ops pack session 4)

- `safe-update` written (user-invoked only): site and production/staging confirmed (production only when the user names it); backup check from UpdraftPlus's own record or the user's clear answer, stopping without a database backup from the last 24 hours; read-only list of updates; an agreed order (WordPress itself last, minor only unless asked); one item at a time, each with its own yes, the old version recorded first; a health check after each (WP-CLI boots, home and login pages answer, no fatal-error message); on failure, stop and offer deactivation, the old version or the backup, each with its own yes.
- Never `--all`, several slugs at once, `--force` on an update, auto-update changes or deletions.
- Safety rules: the backup check may use a plugin's own record or the user's clear answer.

### 0.0.3 — the link audit (7 Dec 2026, Ops pack session 3)

- `link-audit` written on the Link Monitor's two read-only abilities, through the MCP Adapter: a check that both abilities are present, up to 10 pages of failing links, triage into Gone / Moved / Server trouble (Unconfirmed and Blocked on request) ranked by uses and age, the places behind the ten most-used, and a plain report with one suggested fix each. Advice only; it never opens the failing addresses itself.
- `connect-site`: the dedicated `claude-ops` user needs only the Editor role (the abilities' capability is `edit_others_posts` by default), not an administrator.

### 0.0.2 — connecting sites and the health brief (7 Dec 2026, Ops pack session 2)

- New `connect-site` skill: a set-up guide for a WP-CLI alias `@<label>` (SSH or local) and, for sites with the Tessory Link Monitor, an MCP Adapter server `wp-<label>` added by the user with `claude mcp add`. No credentials in the chat or the plugin.
- `site-health-brief` written: twelve read-only WP-CLI commands (versions, updates, core and plugin checksums, debug settings, scheduled tasks, administrators), judged Critical / Needs attention / Fine and reported worst first.
- `link-audit` placeholder now names the MCP route.
- Safety rules: always target a site by its label; run only the commands each skill lists.
- Not yet tested against a live site (planned on the lab sites and the testbed).

### 0.0.1 — skeleton (7 Dec 2026)

- Marketplace `tessory-skills` with its first plugin, `wp-ops`.
- Four skill placeholders: `site-health-brief`, `link-audit`, `safe-update`, `cache-purge`. The two that change a site run only when the user invokes them.
- Shared safety rules in `references/safety-rules.md`.
- CI check: `claude plugin validate --strict`.
