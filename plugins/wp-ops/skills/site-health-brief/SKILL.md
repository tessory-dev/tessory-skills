---
name: site-health-brief
description: Read-only health brief for a WordPress site — WordPress, PHP and database versions, active plugins and themes with pending updates, Site Health results and anything risky, explained in plain words. Use when the user asks how a WordPress site is doing, what needs updating, or for a morning check of their site.
---

# Site health brief

**Status: skeleton (v0.0.1).** The working steps are written in Ops pack session 4. Until then, say that this skill is not built yet.

Follow `${CLAUDE_PLUGIN_ROOT}/references/safety-rules.md` throughout. This skill only reads; it never changes a site.

## What it will do

1. Confirm which site and whether it is production or staging.
2. Gather, through core WordPress abilities (`core/get-site-info`, `core/get-environment-info`) where the site exposes them, or through read-only WP-CLI commands:
   - WordPress, PHP, MySQL or MariaDB versions, and whether each is still supported
   - active plugins and the theme, with available updates and any that are closed or abandoned
   - Site Health status and its critical items
   - scheduled tasks that are overdue
3. Report in plain words, worst first: what is fine, what needs updating, what looks risky, and what to do next.
4. If the Link Monitor is installed, offer the `link-audit` skill as the next step.

## Not in this skill

Fixing anything. Offer `safe-update` for updates; everything else is advice only.
