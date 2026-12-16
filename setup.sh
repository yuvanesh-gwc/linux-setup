#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config/app.env"
LOG_FILE="$SCRIPT_DIR/logs/setup.log"

log() { echo "[$(date '+%F %T')] $*" | tee -a "$LOG_FILE"; }

[[ $EUID -eq 0 ]] || { echo "Run with sudo"; exit 1; }


if id "$SERVICE_USER" &>/dev/null; then
  log "User $SERVICE_USER already exists"
else
  useradd --system --no-create-home --shell /usr/sbin/nologin "$SERVICE_USER"
  log "Created user $SERVICE_USER"
fi

mkdir -p "$APP_DIR"
chown -R "$SERVICE_USER:$SERVICE_USER" "$APP_DIR"
chmod 750 "$APP_DIR"
log "Set $APP_DIR to 750, owner $SERVICE_USER"

mkdir -p "$ENV_DIR"
cat > "$ENV_DIR/myapp.env" <<ENVEOF
APP_ENV=$APP_ENV
APP_PORT=$APP_PORT
APP_DIR=$APP_DIR
ENVEOF
chown root:"$SERVICE_USER" "$ENV_DIR/myapp.env"
chmod 640 "$ENV_DIR/myapp.env"
log "Env file written (640)"

log "Running health check..."
if "$SCRIPT_DIR/scripts/healthcheck.sh" | tee -a "$LOG_FILE"; then
  log "SETUP SUCCESS"
else
  log "SETUP FAILED - health check failed"; exit 1
fi