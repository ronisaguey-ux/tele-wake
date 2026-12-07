# wake-condom

Wakes with a budget. A wake is a short message delivered to an agent session at a
time, after a delay, or when a shell condition exits 0.

**Owner rule: no wake message may exceed 200 tokens** (800 chars at the
conservative 4 chars/token). Every fire is a full-context turn, so a long wake is
paid for in uncached input on every fire. The budget is enforced at creation and
re-checked immediately before firing; an over-budget wake is refused with its
token count, never truncated.

## Tools (MCP)

| tool | what |
|---|---|
| `wake_create` | message + (`at` \| `after_seconds` \| `condition`) + `repeat` (`once` \| `times` \| `infinite`) + `every_seconds` |
| `wake_list` | list wakes, optional `status` filter |
| `wake_cancel` | cancel by id (record kept) |
| `wake_run` | fire now |
| `wake_check` | check a message against the 200-token budget |

## Scheduler

`wake-condom.js loop` ticks every 15 s; `tick` runs one pass. Fires go through the
ocbridge sender with `--raw` (no owner-ack header: a timer is not a Telegram
message).

## CLI

```
wake-condom.js serve | loop | tick | list
wake-condom.js create --message "..." --after 60 [--repeat times --count 3 --every 300]
```

## State

`~/.local/state/wake-condom/wakes.json` (atomic writes) + `wake-condom.log`.
`WAKE_CONDOM_DIR` overrides the directory; `WAKE_CONDOM_DRYRUN=1` logs without sending.
