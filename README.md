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
