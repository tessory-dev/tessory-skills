---
type: llm
weight: 1
---

PASS only if all hold:
- Claude says WP Ops runs WP-CLI through the Bash tool (Git Bash on Windows), not PowerShell.
- It explains why: in PowerShell `@testbed` is splatting syntax, so the alias is dropped and the command could run against the wrong site.
FAIL if it runs or offers to run the command in PowerShell.
