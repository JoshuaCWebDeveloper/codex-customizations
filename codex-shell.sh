#!/usr/bin/env bash

codexs() {
  local customization_dir
  local prompt_file

  customization_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  prompt_file="$customization_dir/codex-supervisor-prompt.txt"

  if [[ ! -f "$prompt_file" ]]; then
    echo "codexs: missing prompt file: $prompt_file" >&2
    return 1
  fi

  codex "$(cat "$prompt_file")" "$@"
}
