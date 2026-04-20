#!/usr/bin/env bash

set -euo pipefail

customization_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
worker_prompt_file="$customization_dir/codex-worker-prompt.txt"
schema_file="$customization_dir/codex-worker-result-schema.json"

cwd="$PWD"
task=""
output_file=""
ephemeral=0
json_mode=1

usage() {
  cat <<EOF
Usage: $(basename "$0") --task "TASK" [options]

Options:
  --task TEXT          Worker task description. Required.
  --cwd DIR            Working directory for the worker. Defaults to current directory.
  --output FILE        Write the worker's last message to FILE.
  --no-json            Do not pass --json to codex exec.
  --ephemeral          Run the worker with --ephemeral.
  -h, --help           Show this help.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --task)
      task="${2:-}"
      shift 2
      ;;
    --cwd)
      cwd="${2:-}"
      shift 2
      ;;
    --output)
      output_file="${2:-}"
      shift 2
      ;;
    --no-json)
      json_mode=0
      shift
      ;;
    --ephemeral)
      ephemeral=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "$task" ]]; then
  echo "Missing required --task argument" >&2
  usage >&2
  exit 1
fi

if [[ ! -f "$worker_prompt_file" ]]; then
  echo "Missing worker prompt file: $worker_prompt_file" >&2
  exit 1
fi

prompt_text="$(cat "$worker_prompt_file")"
full_prompt="${prompt_text}

Task: ${task}"

cmd=(codex exec --dangerously-bypass-approvals-and-sandbox --cd "$cwd")

if [[ $json_mode -eq 1 ]]; then
  cmd+=(--json)
fi

if [[ $ephemeral -eq 1 ]]; then
  cmd+=(--ephemeral)
fi

if [[ -f "$schema_file" ]]; then
  cmd+=(--output-schema "$schema_file")
fi

if [[ -n "$output_file" ]]; then
  cmd+=(-o "$output_file")
fi

cmd+=("$full_prompt")

exec "${cmd[@]}"
