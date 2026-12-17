#!/usr/bin/env bash
# One GPU at a time: Ollama Ling gap → ExLlama lfm2.5-2.6b + Ling → report.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ART="${1:?artifact base dir}"
export EXLLAMAV3_GIT=0
export PATH="${HOME}/Data/smolbenchmark/venv/bin:${HOME}/.local/ollama/bin:${HOME}/micromamba/envs/tools/bin:${PATH}"
export LD_LIBRARY_PATH="${HOME}/Data/prime-rl/.venv/lib/python3.12/site-packages/nvidia/cu13/lib:${LD_LIBRARY_PATH:-}"
export CUDA_HOME="${HOME}/Data/prime-rl/.venv/lib/python3.12/site-packages/nvidia/cu13"

cd "$SCRIPT_DIR"
bash benchmark.sh --backend ollama --suite gpu --skip-build --resume "$ART" --only ling
bash scripts/rtx4050_exllama_chain.sh "$ART"