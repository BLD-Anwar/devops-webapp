#!/usr/bin/env bash
# Checks disk, memory, CPU and /health. Exit code 1 if anything warns.
set -uo pipefail
LOG=${LOG_FILE:-/var/log/webapp/health.log}
URL=${HEALTH_URL:-http://127.0.0.1/health}
DISK_MAX=${DISK_MAX:-80}; MEM_MAX=${MEM_MAX:-80}; CPU_MAX=${CPU_MAX:-80}
status=0

log() { echo "$(date '+%F %T') [$1] $2" | tee -a "$LOG"; }
check() { # name value limit
  if (( $2 >= $3 )); then log WARN "$1 ${2}% (limit ${3}%)"; status=1
  else log OK "$1 ${2}%"; fi
}
cpu_sample() { awk '/^cpu /{print $2+$3+$4+$7+$8+$9, $5+$6}' /proc/stat; }

mkdir -p "$(dirname "$LOG")" && touch "$LOG" || { echo "Cannot write $LOG" >&2; exit 2; }
check Disk "$(df -P / | awk 'NR==2{print $5+0}')" "$DISK_MAX"
check Memory "$(free | awk '/^Mem:/{printf "%d", ($2-$7)*100/$2}')" "$MEM_MAX"
read -r b1 i1 <<< "$(cpu_sample)"; sleep 1; read -r b2 i2 <<< "$(cpu_sample)"
total=$(( b2 - b1 + i2 - i1 ))
check CPU "$(( total > 0 ? (b2 - b1) * 100 / total : 0 ))" "$CPU_MAX"

if curl -fsS --max-time 5 "$URL" >/dev/null 2>&1; then log OK "App /health responding"
else log WARN "App /health NOT responding"; status=1; fi
exit $status
