# Tessory Skills

Plugins and skills for Claude Code and Cowork, from [Tessory](https://tessory.app), Bengaluru.

> **Release candidate.** The first plugin, WP Ops, is at 0.1.0-rc.5. On a "go" this repository becomes public as a 0.x preview; 1.0 follows after about four weeks of use. Until then, nothing here is supported.

## Plugins

| Plugin | What it does | Status |
|---|---|---|
| [**WP Ops**](plugins/wp-ops/) (`wp-ops`) | Looks after WordPress sites from Claude: a site health brief, a broken-link audit, a safe update routine and a cache purge. Read-only by default; nothing changes on a site without your yes for that change and a recent backup. | Release candidate (0.1.0-rc.5) |

## Install

You need Claude Code. In a terminal (PowerShell, Terminal or Git Bash):

```
claude plugin marketplace add tessory-dev/tessory-skills
```

```
claude plugin install wp-ops@tessory-skills
```

Then start Claude Code and connect your first site: type `/wp-ops:connect-site`, or just ask "connect my WordPress site". The full walk-through, from SSH to your first health brief, is in the [install guide](docs/install.md).

To get new versions later:

```
claude plugin marketplace update tessory-skills
```

```
claude plugin update wp-ops@tessory-skills
```

## Safety

WP Ops reads first and changes things only when you ask. It never runs database commands, PHP code, user changes or search-and-replace, and two hooks inside Claude Code refuse them even if Claude tries. The rules are in [`plugins/wp-ops/references/safety-rules.md`](plugins/wp-ops/references/safety-rules.md); how each one is enforced is in the [WP Ops README](plugins/wp-ops/README.md#safety).

Found a security problem? Please write to **hello@tessory.app** rather than opening a public issue.

## For contributors

Before each commit, check the marketplace and every plugin, and run the hook tests:

```
claude plugin validate . --strict
```

```
bash tests/guard-test.sh && bash tests/abilities-test.sh && bash tests/context-test.sh
```

CI runs the same checks on every pull request. Eval cases for Claude Code's `claude plugin eval` are in [`plugins/wp-ops/evals/`](plugins/wp-ops/evals/), and the live checks on a staging site in [`tests/live/`](tests/live/).

## Licence

MIT. See [LICENSE](LICENSE).

WordPress is a trademark of the WordPress Foundation. Tessory is not affiliated with or endorsed by the WordPress Foundation. Claude and Claude Code are products of Anthropic; Tessory is not affiliated with Anthropic.
