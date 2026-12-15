#!/usr/bin/env bash
set -euo pipefail

echo "[ValidateService] Checking /health..."
for i in {1..10}; do
  if curl -fsS http://127.0.0.1:5000/health; then
    echo ""
    echo "[ValidateService] Checking /items..."
    curl -fsS http://127.0.0.1:5000/items
    echo ""
    echo "[ValidateService] Validation passed."
    exit 0
  fi
  sleep 2
done

echo "[ValidateService] ERROR: App did not become healthy in time." >&2
exit 1
