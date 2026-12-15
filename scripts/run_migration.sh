#!/usr/bin/env bash
set -euo pipefail

AWS_REGION="${AWS_REGION:-us-east-1}"
APP_DIR="/opt/db-migration-app"
JDBC_JAR="${JDBC_JAR:-/opt/liquibase/lib/postgresql.jar}"
LIQUIBASE_BIN="${LIQUIBASE_BIN:-liquibase}"

if [[ "${DEPLOYMENT_GROUP_NAME:-}" == *"prod"* ]]; then
  SECRET_ID="db-migration-cicd/prod/db"
else
  SECRET_ID="db-migration-cicd/dev/db"
fi

echo "[AfterInstall] Fetching DB secret '${SECRET_ID}' in '${AWS_REGION}'..."
SECRET_JSON="$(aws secretsmanager get-secret-value \
  --region "${AWS_REGION}" \
  --secret-id "${SECRET_ID}" \
  --query SecretString \
  --output text)"

DB_HOST="$(echo "${SECRET_JSON}" | jq -r '.host')"
DB_PORT="$(echo "${SECRET_JSON}" | jq -r '.port // 5432')"
DB_NAME="$(echo "${SECRET_JSON}" | jq -r '.dbname')"
DB_USER="$(echo "${SECRET_JSON}" | jq -r '.username')"
DB_PASS="$(echo "${SECRET_JSON}" | jq -r '.password')"

if [[ -z "${DB_HOST}" || "${DB_HOST}" == "null" || "${DB_HOST}" == *"placeholder"* ]]; then
  echo "[AfterInstall] ERROR: Invalid RDS host in Secrets Manager (${DB_HOST})." >&2
  exit 1
fi

TMP_PROPS="$(mktemp /tmp/liquibase.XXXXXX.properties)"
trap 'rm -f "${TMP_PROPS}"' EXIT
chmod 600 "${TMP_PROPS}"

cat > "${TMP_PROPS}" <<EOF
changeLogFile=db.changelog-master.yaml
url=jdbc:postgresql://${DB_HOST}:${DB_PORT}/${DB_NAME}
username=${DB_USER}
password=${DB_PASS}
classpath=${JDBC_JAR}
EOF

TAG_NAME="pre-deploy-${DEPLOYMENT_ID:-manual-$(date +%Y%m%d%H%M%S)}"

pushd "${APP_DIR}/liquibase" >/dev/null
echo "[AfterInstall] Tagging current DB state: ${TAG_NAME}"
"${LIQUIBASE_BIN}" --defaults-file="${TMP_PROPS}" tag "${TAG_NAME}"

echo "[AfterInstall] Running Liquibase update..."
"${LIQUIBASE_BIN}" --defaults-file="${TMP_PROPS}" update
popd >/dev/null

echo "[AfterInstall] Liquibase migration completed successfully."
