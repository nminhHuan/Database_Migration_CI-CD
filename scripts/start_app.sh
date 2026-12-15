#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/opt/db-migration-app"
PID_FILE="/var/run/db-migration-app.pid"
LOG_FILE="/var/log/db-migration-app.log"

export AWS_REGION="${AWS_REGION:-us-east-1}"
if [[ "${DEPLOYMENT_GROUP_NAME:-}" == *"prod"* ]]; then
  export DB_SECRET_ID="db-migration-cicd/prod/db"
else
  export DB_SECRET_ID="db-migration-cicd/dev/db"
fi

echo "[ApplicationStart] Installing Python dependencies..."
pip3 install -q -r "${APP_DIR}/app/requirements.txt"

echo "[ApplicationStart] Starting Flask app (DB_SECRET_ID=${DB_SECRET_ID})..."
nohup python3 "${APP_DIR}/app/app.py" > "${LOG_FILE}" 2>&1 &
echo $! > "${PID_FILE}"

sleep 2
echo "[ApplicationStart] Started with PID=$(cat "${PID_FILE}")."
