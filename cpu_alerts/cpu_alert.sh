#!/usr/bin/env bash
set -euo pipefail

# ---------- CONFIG ----------
WEBHOOK_URL="<slack webhook link>"
THRESHOLD=85        # % CPU
CONSECUTIVE=3       # how many checks in a row
STATE_FILE="/tmp/cpu_alert_state"
HOST="$(hostname -f 2>/dev/null || hostname)"
# ----------------------------

# requires: sysstat (mpstat)
CPU_IDLE=$(mpstat 1 1 | awk '/Average:/ {print $NF}')
CPU_USED=$(awk -v idle="$CPU_IDLE" 'BEGIN {printf "%.0f", 100 - idle}')

COUNT=0
[[ -f "$STATE_FILE" ]] && COUNT=$(cat "$STATE_FILE")

if (( CPU_USED >= THRESHOLD )); then
  COUNT=$((COUNT + 1))
else
  COUNT=0
fi

echo "$COUNT" > "$STATE_FILE"

if (( COUNT >= CONSECUTIVE )); then
  TEXT="🚨 *CPU Alert*\n• Host: \`${HOST}\`\n• Usage: *${CPU_USED}%*\n• Threshold: ${THRESHOLD}%\n• Sustained for: ${COUNT} min"

  curl -s -X POST -H 'Content-type: application/json' \
    --data "$(jq -nc --arg text "$TEXT" '{text: $text}')" \
    "$WEBHOOK_URL"

  # reset so you only get one alert per incident
  echo 0 > "$STATE_FILE"
fi
