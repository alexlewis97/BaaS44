#!/usr/bin/env bash
set -euo pipefail

ENV_NAME="${BASE44_ENV:-production}"
LOG_DIR="logs"
mkdir -p "$LOG_DIR"
TIMESTAMP=$(date -u +"%Y%m%dT%H%M%SZ")
LOG_FILE="$LOG_DIR/base44-${ENV_NAME}-${TIMESTAMP}.log"

{
  echo "[$(date -u +"%Y-%m-%dT%H:%M:%SZ")] Starting Base44 CI for $ENV_NAME"

  if [[ -z "${BASE44_AUTH_TOKEN:-}" ]]; then
    echo "ERROR: BASE44_AUTH_TOKEN is not set; cannot authenticate with Base44 CLI."
    exit 1
  fi

  echo "Running npx base44 whoami"
  npx base44 whoami

  echo "Pushing entities"
  npx base44 entities push

  echo "Generating types"
  npx base44 types generate

  echo "Building project"
  npm run build

  echo "Deploying Base44 resources"
  npx base44 deploy -y

  echo "[$(date -u +"%Y-%m-%dT%H:%M:%SZ")] Base44 CI completed successfully"
} | tee "$LOG_FILE"

echo "Logs saved to $LOG_FILE"
