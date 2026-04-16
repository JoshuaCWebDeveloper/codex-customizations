# Codex Customizations

This directory holds reusable Codex CLI customizations that work across projects without requiring repo setup.

## Files

- `codex-shell.sh`: defines the `codexs` shell function
- `codex-supervisor-prompt.txt`: startup instructions for supervisor sessions
- `codex-worker-prompt.txt`: standard prompt for delegated worker sessions
- `codex-worker-result-schema.json`: structured output schema for worker sessions
- `spawn-worker.sh`: helper script for launching a worker with the standard prompt and schema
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

From a supervisor session, prefer the worker helper:

```bash
/home/joshua/codex-customizations/spawn-worker.sh \
  --cwd "$PWD" \
  --task "Implement <specific task here>"
```

Optional flags:

```bash
/home/joshua/codex-customizations/spawn-worker.sh \
  --cwd "$PWD" \
  --ephemeral \
  --output .codex-worker-result.json \
  --task "Implement <specific task here>"
```

The helper passes the standard worker prompt automatically and attaches the worker result schema when it is available. Use a separate worktree only when the supervisor judges that isolation is worth it.
