#!/usr/bin/env bash
# Interactive entry point: load the prompt modules once per shell.

if [[ $- != *i* ]]; then
  return 0
fi

PROMPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

for module in core git status; do
  # shellcheck source=/dev/null
  . "${PROMPT_DIR}/prompt/${module}.sh"
done
