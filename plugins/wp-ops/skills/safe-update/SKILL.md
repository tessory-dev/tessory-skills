---
name: safe-update
description: Safe WordPress update routine with WP-CLI — checks for a recent backup, updates one plugin, theme or core release at a time with your confirmation for each, and runs a health check after every step. Run only when the user explicitly asks for it.
disable-model-invocation: true
---

# Safe update routine

**Status: skeleton (v0.0.1).** The working steps are written in Ops pack session 4. Until then, say that this skill is not built yet and make no changes.

This skill can change a site. Follow `${CLAUDE_PLUGIN_ROOT}/references/safety-rules.md` exactly: rules 1–4 apply to every step.

## What it will do

1. Confirm the site and whether it is production or staging. Recommend staging first.
2. Run the backup check (rule 3). Stop if it fails.
3. List what has updates (read-only: `wp core check-update`, `wp plugin list --update=available`, `wp theme list --update=available`), with versions and anything known to be risky.
4. Ask the user which items to update and in what order. Suggest minor releases before major ones and core last.
5. For each item, one at a time:
   - show the exact command, for example `wp plugin update <slug>`, and wait for a clear yes
   - run it
   - run the health check (rule 4); if anything broke, stop and give the rollback steps
6. Summarise what changed, what was skipped and why.

## Never

Update everything in one command (`--all`), update without a confirmed backup, or carry on after a failed health check.
