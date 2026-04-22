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
background=0
job_name=""

usage() {
  cat <<EOF
Usage: $(basename "$0") --task "TASK" [options]

Options:
  --task TEXT          Worker task description. Required.
  --cwd DIR            Working directory for the worker. Defaults to current directory.
  --output FILE        Write the worker's last message to FILE.
  --background         Start the worker in the background and return immediately.
  --job-name NAME      Name to use for background job files.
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
    --background)
      background=1
      shift
      ;;
    --job-name)
      job_name="${2:-}"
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

if [[ -z "$output_file" ]]; then
  mkdir -p "$cwd/.codex-supervisor"
  if [[ -z "$job_name" ]]; then
    job_name="worker-$(date '+%Y%m%d-%H%M%S')-$$"
  fi
  output_file="$cwd/.codex-supervisor/${job_name}.json"
fi

mkdir -p "$cwd/.codex-supervisor"
job_id="$(basename "$output_file" .json)"
log_file="$cwd/.codex-supervisor/${job_id}.log"
meta_file="$cwd/.codex-supervisor/${job_id}.meta"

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

cmd+=(-o "$output_file")

cmd+=("$full_prompt")

echo "spawn-worker: output_file=$output_file" >&2

if [[ $background -eq 1 ]]; then
  {
    printf 'job_id=%q\n' "$job_id"
    printf 'cwd=%q\n' "$cwd"
    printf 'output_file=%q\n' "$output_file"
    printf 'log_file=%q\n' "$log_file"
    printf 'started_at=%q\n' "$(date -Iseconds)"
    printf 'task=%q\n' "$task"
  } > "$meta_file"

  (
    set +e
    "${cmd[@]}" > "$log_file" 2>&1
    status=$?
    {
      printf 'exit_code=%q\n' "$status"
      printf 'finished_at=%q\n' "$(date -Iseconds)"
    } >> "$meta_file"
    exit "$status"
  ) &

  pid=$!
  printf 'pid=%q\n' "$pid" >> "$meta_file"
  echo "spawn-worker: background pid=$pid" >&2
  echo "spawn-worker: meta_file=$meta_file" >&2
  exit 0
fi

exec "${cmd[@]}"
