#!/usr/bin/env bash
# Link tele-wake into ~/.local/bin, install the scheduler unit, register the MCP.
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin"
mkdir -p "$BIN" "$HOME/.config/systemd/user"

ln -sfn "$R/wake-condom/bin/wake-condom.js" "$BIN/wake-condom"
chmod +x "$R/wake-condom/bin/wake-condom.js"

install -m 644 "$R/systemd/wake-condom.service" "$HOME/.config/systemd/user/wake-condom.service"
systemctl --user daemon-reload
systemctl --user enable --now wake-condom.service

python3 - "$R" <<'PY'
import json, sys, pathlib
root = sys.argv[1]
cfg_path = pathlib.Path.home() / ".config/tool-call-compactor/tcc.config.json"
cfg = json.loads(cfg_path.read_text())
cfg.setdefault("mcp", {})["wake-condom"] = {
    "type": "local",
    "command": ["/usr/bin/node", f"{root}/wake-condom/bin/wake-condom.js", "serve"],
}
groups = cfg.setdefault("groups", {})
groups["wake"] = {
    "description": "wake-condom: budgeted wakes (<=200 tokens) fired at a time, after a delay, or on a shell condition; one-shot, N times, or infinite.",
    "tools": ["wake_create", "wake_list", "wake_cancel", "wake_run", "wake_check"],
}
cfg_path.write_text(json.dumps(cfg, indent=2) + "\n")
print("registered wake-condom MCP + group wake")
PY
echo "tele-wake installed: restart agent TUIs to pick up the MCP."
