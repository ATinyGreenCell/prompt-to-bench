#!/usr/bin/env bash
# Language ablation: the same 16 tasks with the request written in Spanish, Hindi or
# Swahili (bench/prompts/translations.yaml). The system prompt stays in English, as when
# a student pastes the tutorial's starter prompt and writes the spec in their own language.
# Usage: bash bench/run_lang.sh <run-name> <model> [<model> ...]
set -u
cd "$(dirname "$0")/.."
# Keep the laptop awake (no suspend on idle or lid close) while the benchmark runs.
INHIBIT=()
if command -v systemd-inhibit >/dev/null 2>&1; then
  INHIBIT=(systemd-inhibit --what=sleep:idle:handle-lid-switch --who=prompt-to-bench --why="benchmark running")
fi
RUN=${1:?usage: run_lang.sh <run-name> <models...>}; shift
[ $# -ge 1 ] || { echo "usage: run_lang.sh <run-name> <model> [<model> ...]" >&2; exit 2; }
TASKS=$(.venv/bin/python bench/paper_tasks.py) || exit 1  # contributed tasks have no translations
for lang in es hi sw; do
  ${INHIBIT[@]+"${INHIBIT[@]}"} .venv/bin/python bench/run_bench.py --run "$RUN" --lang "$lang" \
      --prompts bench/prompts/translations.yaml --tasks $TASKS --models "$@"
done
