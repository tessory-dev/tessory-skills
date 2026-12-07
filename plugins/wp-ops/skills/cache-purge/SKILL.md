---
name: cache-purge
description: Cache purge playbook for WordPress sites using Elementor and WP Rocket — clears the right caches in the right order after a change, with your confirmation first, then checks the pages render. Run only when the user explicitly asks for it.
disable-model-invocation: true
---

# Cache purge playbook

**Status: skeleton (v0.0.1).** The working steps are written in Ops pack session 5. Until then, say that this skill is not built yet and make no changes.

This skill changes cached files, not content. Follow `${CLAUDE_PLUGIN_ROOT}/references/safety-rules.md`: rules 1, 2, 4 and 5 apply. The backup check (rule 3) is not needed, because clearing a cache loses no data.

## What it will do

1. Confirm the site, and detect which of Elementor and WP Rocket are active (read-only).
2. Show the order it will clear, with the exact command for each step, and wait for a clear yes:
   - Elementor: regenerate CSS and data
   - WP Rocket: clear the page cache, then preload if the user wants it
   - the WordPress object cache, if one is in use
   - a note on any CDN or host cache it cannot reach, for the user to clear themselves
3. Run each step and report the result.
4. Load the home page and one page the user names, and confirm they render.

## Not in this skill

Changing Elementor or WP Rocket settings.
