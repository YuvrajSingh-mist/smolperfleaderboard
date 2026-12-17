# Hybrid suite model search (llama.cpp + Ollama)

**Hardware story:** 6 GB VRAM + ~8 GB system RAM, `-c 40960`, `Q4_K_M`, partial GPU offload (`-ngl` / Ollama `num_gpu`). **No ExLlama** on `--suite hybrid`.

**Selection rules (from `benchmark.sh` / README):**

- GGUF on Hugging Face that **both** backends can load (standard llama.cpp + Ollama Modelfile).
- **Oversized** for full GPU at `-ngl 99` on this laptop — not small MoE/dense that already sit in `--suite gpu`.
- Prefer **MoE / hybrid architectures** for the narrative (large total params, modest active).
- One **`HYBRID_NGL_UNIFIED`** across all hybrid rows after `hybrid_ngl_probe.sh`.

Sizes below are **on-disk Q4_K_M** from the Hugging Face `tree/main` API (Dec 2025). Runtime KV at 40k ctx adds on top; smoke at `-c 40960` is authoritative.

## Tier A — in harness today (hybrid `MODELS[]`)

| Model | HF GGUF repo | Q4_K_M size | Notes |
|--------|----------------|------------|--------|
| **LFM2.5-8B-A1B** | `LiquidAI/LFM2.5-8B-A1B-GGUF` | **5.16 GB** | Liquid MoE hybrid baseline. |
| **Mellum2.1-12B-A2.5B** | `JetBrains/Mellum2.1-12B-A2.5B-Thinking-GGUF` | **8.07 GB** | Clear split workload. |
| **gpt-oss-20b** | `unsloth/gpt-oss-20b-GGUF` | **11.62 GB** | Upper 6+8 GB band — unified N may be low; downloads via `benchmark.sh` `GGUF_SOURCES`. |
| **gemma3-12b-it** | `bartowski/google_gemma-3-12b-it-GGUF` | **7.30 GB** | Large dense hybrid row; gated HF auth. |

## Tier C — do not use for 6+8 hybrid

| Model | Q4_K_M size | Why skip |
|--------|------------|----------|
| OLMoE-1B-7B | 4.21 GB | Fits **gpu** suite |
| Qwen3-8B | 5.03 GB | Fits **gpu** suite |
| Nemotron-3-Nano-4B | ~2.8 GB (gpu table) | Fits **gpu** suite |
| YUA-MoE-9.45B | 5.97 GB | Likely **gpu**-only band; niche checkpoint repo |
| Qwen3-30B-A3B | 18.63 GB | Needs far more than 8 GB RAM offload |
| Nemotron-3-Nano-30B-A3B | 22.42 GB | Same |
| Granite 4.0-H-Small | 19.75 GB | Same |
| Mixtral 8×7B / 24B+ community MoE GGUFs | 24 GB+ | Same |

## Other HF MoE GGUF surfaced in search (not shortlisted)

Community merges (`DavidAU/*`, `mradermacher/*`, `noctrex/*` MXFP4_MOE) — uneven Ollama/llama.cpp support, odd quants, or 18–80B total params. Prefer **vendor or bartowski/lmstudio-community** packs when expanding.

Examples checked but not recommended without extra validation:

- `jungwon-ai/YUA-MoE-9.45B-step27500-GGUF` — 5.97 GB Q4_K_M
- `mradermacher/Qwen3-MOE-2x4B-8B-Jan-Nano-Instruct-II-GGUF` — popular merges, not in gpu/hybrid story yet
- `noctrex/LFM2-8B-A1B-MXFP4_MOE-GGUF` — MXFP4, not Q4_K_M fair set

## Recommended next step

1. On the laptop: `bash benchmark.sh --hybrid-ngl-probe` (downloads missing GGUFs, ensures llama.cpp + Ollama, then engine smoke for unified N). **Do not** hand-run `hf download`.
2. When `HYBRID_NGL_UNIFIED` is patched, start the sweep: `bash benchmark.sh --suite hybrid --skip-build`.

**Do not** re-add Nemotron-30B-A3B or Qwen3-30B to hybrid for this machine without a much larger RAM budget and a different suite definition.