#!/usr/bin/env bash
# Remove one-off laptop ops helpers after a full GPU-suite artifact run (gitignored scripts/).
set -euo pipefail
ART="${1:?artifact base dir}"
SN="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_OLLAMA=156
TARGET_EXL=60

ollama_n=$(find "$ART/ollama" -name profile_export_aiperf.json 2>/dev/null | wc -l | tr -d ' ')
exl_n=$(find "$ART/exllamav3" -name profile_export_aiperf.json 2>/dev/null | wc -l | tr -d ' ')

if [ "$ollama_n" -lt "$TARGET_OLLAMA" ] || [ "$exl_n" -lt "$TARGET_EXL" ]; then
  echo "Not complete yet (ollama=${ollama_n}/${TARGET_OLLAMA} exllama=${exl_n}/${TARGET_EXL}); ops scripts left in place."
  exit 1
fi

rm -f "$SN/scripts/rtx4050_queue_after_cooldown.sh" \
  "$SN/scripts/rtx4050_finish_gap.sh" \
  "$SN/scripts/rtx4050_exllama_chain.sh" \
  "$SN/scripts/rtx4050_cleanup_ops.sh"
echo "$(date -Iseconds) OPS_SCRIPTS_REMOVED ollama=${ollama_n} exllama=${exl_n}" >> "$ART/heartbeat.log"
echo "Removed one-off queue/finish/chain ops scripts from $SN/scripts/"