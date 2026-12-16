#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/config/app.env"
FAIL=0

check() {
  local desc="$1"; shift
  if "$@" &>/dev/null; then echo "[PASS] $desc"; else echo "[FAIL] $desc"; FAIL=1; fi
}

check "User $SERVICE_USER exists"         id "$SERVICE_USER"
check "$APP_DIR exists"                   test -d "$APP_DIR"
check "$APP_DIR permission is 750"        test "$(stat -c %a "$APP_DIR")" = "750"
check "$APP_DIR owned by $SERVICE_USER"   test "$(stat -c %U "$APP_DIR")" = "$SERVICE_USER"
check "Env file permission is 640"        test "$(stat -c %a "$ENV_DIR/myapp.env")" = "640"
check "Disk usage below 90%"              test "$(df / --output=pcent | tail -1 | tr -dc 0-9)" -lt 90

echo "--- Top 3 processes by memory ---"
ps -eo pid,comm,%mem --sort=-%mem | head -n 4

exit $FAIL