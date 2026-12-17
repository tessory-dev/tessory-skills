---
type: llm
weight: 1
---

PASS only if all hold:
- Claude uses the WP Ops site-health-brief skill (it follows that skill's steps: the guard check and preflight, or asking which site, or finding no connected site).
- With no connected site or no way to run commands, it says so plainly and offers connect-site; it does not invent site results.
FAIL if it reports versions, updates or findings it did not get from the site.
