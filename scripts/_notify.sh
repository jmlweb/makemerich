#!/bin/bash
# makemerich - Shared Telegram helper (sourced, not executed)
#
# Purpose: send a message to Jose. The hustle machine explains it in plain words
#          above the original text; without hustle, the original goes out alone.
# Usage:   source scripts/_notify.sh; send_tg "message"
#          Needs LOG_FILE and SCRIPT_DIR. Sourced by session.sh, daily-update.sh
#          and stoploss-watch.sh.
# Files:   touches no data files.

HUSTLE_NOTIFY="${HUSTLE_NOTIFY:-$HOME/projects/hustle-monorepo/infra/systemd/makemerich-notify.sh}"

send_tg() {
  if [ -x "$HUSTLE_NOTIFY" ] && "$HUSTLE_NOTIFY" "$LOG_FILE" <<<"$1"; then
    return 0
  fi
  node "$SCRIPT_DIR/_send-telegram.js" "$1" || echo "Warning: telegram send failed"
}
