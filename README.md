# Codex Customizations

This directory holds reusable Codex CLI customizations that work across projects without requiring repo setup.

## Files

- `codex-shell.sh`: defines the `codexs` shell function
- `codex-supervisor-prompt.txt`: startup instructions for supervisor sessions
- `codex-worker-prompt.txt`: standard prompt for delegated worker sessions
- `codex-worker-result-schema.json`: structured output schema for worker sessions
- `install.sh`: adds a `source` line to `~/.bashrc`

## Install

Run:

```bash
/home/joshua/codex-customizations/install.sh
```

Then reload your shell:

```bash
source ~/.bashrc
```

## Start A Supervisor Session

Run:

```bash
codexs
```

## Launch A Worker

From a supervisor session, use `codex exec` directly. A typical pattern is:

```bash
codex exec \
  --cd "$PWD" \
  --json \
  --output-schema /home/joshua/codex-customizations/codex-worker-result-schema.json \
  "$(cat /home/joshua/codex-customizations/codex-worker-prompt.txt)

Task: <specific task here>"
```

Use `--ephemeral` if you do not want the worker session persisted. Use a separate worktree only when the supervisor judges that isolation is worth it.
