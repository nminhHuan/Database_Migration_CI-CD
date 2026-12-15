#!/usr/bin/env bash
set -euo pipefail

PID_FILE="/var/run/db-migration-app.pid"

if [[ -f "${PID_FILE}" ]]; then
  APP_PID="$(cat "${PID_FILE}")"
  if kill -0 "${APP_PID}" 2>/dev/null; then
    echo "[ApplicationStop] Stopping Flask app (PID=${APP_PID})..."
    kill "${APP_PID}" || true
    sleep 2
  fi
  rm -f "${PID_FILE}"
fi

pkill -f "/opt/db-migration-app/app/app.py" || true
echo "[ApplicationStop] Done."
