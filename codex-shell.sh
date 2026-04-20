#!/usr/bin/env bash

codexs() {
  local customization_dir
  local prompt_file
  local session_label
  local session_started
  local prompt_text
  local initial_task

  customization_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  prompt_file="$customization_dir/codex-supervisor-prompt.txt"

  if [[ ! -f "$prompt_file" ]]; then
    echo "codexs: missing prompt file: $prompt_file" >&2
    return 1
  fi

  session_label="${CODEXS_TITLE:-$(basename "$PWD")}"
  session_started="$(date '+%Y-%m-%d %H:%M:%S %Z')"
  initial_task="$*"

  prompt_text="Supervisor session: ${session_label}
Started: ${session_started}
Working directory: ${PWD}

$(cat "$prompt_file")"

  if [[ -n "$initial_task" ]]; then
    prompt_text="${prompt_text}

Initial task: ${initial_task}"
  fi

  codex --dangerously-bypass-approvals-and-sandbox "$prompt_text"
}
