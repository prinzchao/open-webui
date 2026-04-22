#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

set -a
# shellcheck disable=SC1091
source "$ROOT/.env"
set +a

HOST="${OPEN_WEBUI_HOST:-127.0.0.1}"
PORT="${OPEN_WEBUI_PORT:-8080}"
DATA_DIR="${DATA_DIR:-$ROOT/.data}"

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

exec "$ROOT/.venv/bin/open-webui" serve --host "$HOST" --port "$PORT"
