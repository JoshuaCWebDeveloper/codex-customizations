#!/usr/bin/env bash

set -euo pipefail

cwd="$PWD"
job_id=""

usage() {
  cat <<EOF
Usage: $(basename "$0") [--cwd DIR] [--job-id ID]

Shows background worker status files from DIR/.codex-supervisor.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --cwd)
      cwd="${2:-}"
      shift 2
      ;;
    --job-id)
      job_id="${2:-}"
      shift 2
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

supervisor_dir="$cwd/.codex-supervisor"

if [[ ! -d "$supervisor_dir" ]]; then
  echo "No .codex-supervisor directory found at: $supervisor_dir"
  exit 0
fi

shopt -s nullglob

if [[ -n "$job_id" ]]; then
  meta_files=("$supervisor_dir/${job_id}.meta")
else
  meta_files=("$supervisor_dir"/*.meta)
fi

if [[ ${#meta_files[@]} -eq 0 ]]; then
  echo "No background worker metadata files found in: $supervisor_dir"
  exit 0
fi

for meta_file in "${meta_files[@]}"; do
  if [[ ! -f "$meta_file" ]]; then
    echo "Missing metadata file: $meta_file"
    continue
  fi

  # shellcheck disable=SC1090
  source "$meta_file"

  status="running"
  if [[ -n "${exit_code:-}" ]]; then
    if [[ "$exit_code" == "0" ]]; then
      status="success"
    else
      status="failed"
    fi
  elif [[ -n "${pid:-}" ]] && ! kill -0 "$pid" 2>/dev/null; then
    status="unknown-stopped"
  fi

  echo "job_id: ${job_id:-$(basename "$meta_file" .meta)}"
  echo "status: $status"
  echo "pid: ${pid:-}"
  echo "cwd: ${cwd:-}"
  echo "started_at: ${started_at:-}"
  echo "finished_at: ${finished_at:-}"
  echo "exit_code: ${exit_code:-}"
  echo "output_file: ${output_file:-}"
  echo "log_file: ${log_file:-}"
  echo "task: ${task:-}"
  echo "---"
done
