#!/usr/bin/env bash

set -euo pipefail

customization_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
shell_file="$customization_dir/codex-shell.sh"
bashrc_file="${HOME}/.bashrc"
source_line="source \"$shell_file\""

if [[ ! -f "$shell_file" ]]; then
  echo "Missing shell file: $shell_file" >&2
  exit 1
fi

if [[ ! -f "$bashrc_file" ]]; then
  touch "$bashrc_file"
fi

if grep -Fqx "$source_line" "$bashrc_file"; then
  echo "Already installed in $bashrc_file"
  exit 0
fi

printf '\n%s\n' "$source_line" >> "$bashrc_file"
echo "Added source line to $bashrc_file"
