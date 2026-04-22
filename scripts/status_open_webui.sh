#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

HOST="${OPEN_WEBUI_HOST:-127.0.0.1}"
PORT="${OPEN_WEBUI_PORT:-8080}"
DATA_DIR="${DATA_DIR:-$ROOT/.data}"
PID_FILE="$DATA_DIR/open-webui.pid"
LABEL="ai.openwebui.local"

if launchctl print "gui/$(id -u)/$LABEL" >/dev/null 2>&1; then
  echo "Service: loaded ($LABEL)"
  PID="$(launchctl print "gui/$(id -u)/$LABEL" 2>/dev/null | awk -F'= ' '/pid =/ {print $2; exit}')"
  if [[ -n "${PID:-}" ]]; then
    echo "Process: running (PID $PID)"
  else
    echo "Process: loaded, no PID reported"
  fi
else
  echo "Service: not loaded"
  if [[ -f "$PID_FILE" ]]; then
    PID="$(cat "$PID_FILE")"
    if kill -0 "$PID" 2>/dev/null; then
      echo "Process: running (PID $PID)"
    else
      echo "Process: stale PID file"
    fi
  else
    echo "Process: no PID file"
  fi
fi

if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  echo "Port: listening on $PORT"
else
  echo "Port: not listening on $PORT"
fi

if curl -fsS "http://$HOST:$PORT/health" >/dev/null 2>&1; then
  echo "Health: ok"
else
  echo "Health: unavailable"
fi
