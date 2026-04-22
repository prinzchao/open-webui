#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ ! -x "$ROOT/.venv/bin/open-webui" ]]; then
  echo "Missing $ROOT/.venv/bin/open-webui"
  echo "Run: uv venv --python 3.11 .venv && uv pip install -r requirements.local.txt"
  exit 1
fi

if [[ ! -f "$ROOT/.env" ]]; then
  echo "Missing $ROOT/.env"
  exit 1
fi

set -a
# shellcheck disable=SC1091
source "$ROOT/.env"
set +a

HOST="${OPEN_WEBUI_HOST:-127.0.0.1}"
PORT="${OPEN_WEBUI_PORT:-8080}"
DATA_DIR="${DATA_DIR:-$ROOT/.data}"
PID_FILE="$DATA_DIR/open-webui.pid"
LOG_FILE="$ROOT/logs/open-webui.log"
LABEL="ai.openwebui.local"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

mkdir -p "$DATA_DIR" "$ROOT/logs"

if [[ ! -f "$DATA_DIR/config.json" && ! -f "$DATA_DIR/old_config.json" && ! -f "$DATA_DIR/webui.db" ]]; then
  cat > "$DATA_DIR/config.json" <<'JSON'
{
  "version": 0,
  "ui": {},
  "openai": {
    "api_configs": {
      "0": {
        "enable": true,
        "api_type": "responses",
        "connection_type": "external",
        "auth_type": "bearer",
        "headers": {
          "Accept-Encoding": "identity"
        },
        "prefix_id": "",
        "model_ids": [],
        "tags": []
      }
    }
  }
}
JSON
fi

if [[ -f "$PLIST" ]]; then
  rm -f "$PID_FILE"
  launchctl bootstrap "gui/$(id -u)" "$PLIST" 2>/dev/null || true
  launchctl kickstart -k "gui/$(id -u)/$LABEL"
  echo "Open WebUI started: http://$HOST:$PORT"
  echo "Service: $LABEL"
  exit 0
fi

if [[ -f "$PID_FILE" ]]; then
  PID="$(cat "$PID_FILE")"
  if kill -0 "$PID" 2>/dev/null; then
    echo "Open WebUI is already running: http://$HOST:$PORT"
    exit 0
  fi
  rm -f "$PID_FILE"
fi

nohup "$ROOT/.venv/bin/open-webui" serve --host "$HOST" --port "$PORT" >> "$LOG_FILE" 2>&1 &
PID="$!"
echo "$PID" > "$PID_FILE"

echo "Open WebUI started: http://$HOST:$PORT"
echo "PID: $PID"
echo "Log: $LOG_FILE"
