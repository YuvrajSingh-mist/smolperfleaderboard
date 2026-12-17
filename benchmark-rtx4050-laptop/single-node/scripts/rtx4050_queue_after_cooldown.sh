#!/usr/bin/env bash
# Wait until GPU <= max temp, or max wait elapses, then Ollama Ling → ExLlama gaps (one GPU).
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ART="${1:?artifact base dir}"
MAX_TEMP_C="${2:-38}"
POLL_SEC="${3:-30}"
MAX_WAIT_SEC="${4:-600}"

log() { echo "$(date -Iseconds) [queue] $*"; }

gpu_temp_c() {
  nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>/dev/null \
    | head -1 | tr -d ' '
}

start_ts=$(date +%s)
log "WAIT_GPU temp<=${MAX_TEMP_C}C poll=${POLL_SEC}s max_wait=${MAX_WAIT_SEC}s art=$ART"
echo "$(date -Iseconds) QUEUE_FINISH_WAIT temp<=${MAX_TEMP_C}C max_wait=${MAX_WAIT_SEC}s" >> "$ART/heartbeat.log"

while true; do
  t="$(gpu_temp_c || echo 999)"
  elapsed=$(( $(date +%s) - start_ts ))
  log "GPU=${t}C elapsed=${elapsed}s"
  cool_ok=0
  awk -v t="$t" -v m="$MAX_TEMP_C" 'BEGIN { exit !(t+0 <= m+0) }' && cool_ok=1
  if [ "$cool_ok" = 1 ]; then
    log "COOL_OK (${t}C <= ${MAX_TEMP_C}C) — starting rtx4050_finish_gap.sh"
    echo "$(date -Iseconds) QUEUE_FINISH_START gpu=${t}C reason=cool" >> "$ART/heartbeat.log"
    exec bash "$SCRIPT_DIR/scripts/rtx4050_finish_gap.sh" "$ART"
  fi
  if [ "$elapsed" -ge "$MAX_WAIT_SEC" ]; then
    log "MAX_WAIT (${MAX_WAIT_SEC}s) — starting anyway at ${t}C"
    echo "$(date -Iseconds) QUEUE_FINISH_START gpu=${t}C reason=max_wait" >> "$ART/heartbeat.log"
    exec bash "$SCRIPT_DIR/scripts/rtx4050_finish_gap.sh" "$ART"
  fi
  sleep "$POLL_SEC"
done