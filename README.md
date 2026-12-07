# Tessory Skills

Skills and plugins for Claude Code and Cowork, from [Tessory](https://tessory.app).

> **Private, pre-release.** This repository goes public at release. Nothing here is supported yet.

## Plugins

| Plugin | What it does | Status |
|---|---|---|
| [`wp-ops`](plugins/wp-ops/) | WordPress operations: site health brief, broken-link audit, safe update routine, cache purge playbook. Read-only by default. | Pre-release (0.0.6) |

## Install (once public)

In a terminal:

```
claude plugin marketplace add tessory-dev/tessory-skills
claude plugin install wp-ops@tessory-skills
```

## Develop

Check the marketplace and every plugin before each commit:

```
claude plugin validate . --strict
```

## Licence

MIT. See [LICENSE](LICENSE).

WordPress is a trademark of the WordPress Foundation. Tessory is not affiliated with or endorsed by the WordPress Foundation.
