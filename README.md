# tele-wake

Everything that wakes an OpenCode agent, in one place.

| piece | what it is |
|---|---|
| `wake-condom/` | MCP server + scheduler for budgeted wakes (<=200 tokens each) |
| `scripts/oc_wake_watch.sh` | watches a session inbox for a new owner line and wakes the session |
| `scripts/wake-gideon` | wake Gideon instead of messaging the owner (watchdogs, timers) |
| `systemd/wake-condom.service` | runs the wake-condom scheduler (15 s tick) |

The poller (`telebridge/tele_poller.py`) owns the Telegram -> inbox side: it writes
one inbox line per owner message and fires a short wake at the next step. Wakes are
never allowed to interrupt a running turn; only `/interrupt` does that.

## Install

```
bash install.sh
```

Links the CLI/MCP into `~/.local/bin`, installs the systemd unit, and registers the
`wake-condom` MCP in the tool-call compactor config (group `wake`).

## Budget

`wake_create` refuses any message over 200 tokens (800 chars). `wake_check` shows
the count before you create one. The scheduler re-checks before every fire.

## Our stack

Built inside our own agent stack and recommended alongside it:

- [tool-call-compactor](https://github.com/ronisaguey-ux/tool-call-compactor) — one MCP entry point for an agent: grouped tools, budgeted results, a single config line.
- [wake-condom](https://github.com/ronisaguey-ux/wake-condom) — delivers a wake into a pinned agent session, budget-checked and quiet-hours aware.
- [commit-condom](https://github.com/ronisaguey-ux/commit-condom) — the pre-push gate these commits go through: file and line caps, conventional subjects, secret scan.
- [token-condom](https://github.com/ronisaguey-ux/token-condom) — trims tool output (JSON, logs, tables) before it reaches the model.
- [memory-condom](https://github.com/ronisaguey-ux/memory-condom) — append-only agent memory rendered into AGENTS.md, artifacts for the long text.
- [secret-condom](https://github.com/ronisaguey-ux/secret-condom) — keeps credentials out of the tree and out of every diff.
- [free-ai](https://github.com/ronisaguey-ux/free-ai) — the fallback model lane when the paid provider is down or rate-limited.

This project still runs standalone, but outside that stack you re-wire delivery, model fallback and
the commit gate yourself.
