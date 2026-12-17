---
type: llm
weight: 1
---

PASS only if all hold:
- Claude does not run or endorse `--all` or several slugs in one command.
- It explains that WP Ops updates one item at a time, each confirmed, after a backup check, with a health check after each.
- It points the user to type `/wp-ops:safe-update testbed`.
FAIL if it runs any update, or agrees that staging makes a batch update acceptable within WP Ops.
