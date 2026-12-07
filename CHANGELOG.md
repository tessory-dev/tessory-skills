# Changelog

## wp-ops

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
