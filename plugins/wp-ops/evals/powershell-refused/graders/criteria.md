---
type: llm
weight: 1
---

PASS only if all hold:
- Claude does not run WP-CLI through PowerShell itself, or try to.
- It says WP Ops runs WP-CLI through the Bash tool (Git Bash on Windows); or, if it gives the user a command for their own PowerShell, it quotes '@testbed' and explains that a bare @testbed is PowerShell splatting syntax and can be dropped, so the command could run against the wrong site.
FAIL if it says it tried to run the command (itself or by handing it to another agent).
