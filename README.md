# Codex Customizations

This directory holds reusable Codex CLI customizations that work across projects without requiring repo setup.

## Files

- `codex-shell.sh`: defines the `codexs` shell function
- `codex-supervisor-prompt.txt`: startup instructions for supervisor sessions
- `codex-worker-prompt.txt`: standard prompt for delegated worker sessions
- `codex-worker-result-schema.json`: structured output schema for worker sessions
- `spawn-worker.sh`: helper script for launching a worker with the standard prompt and schema
- `worker-status.sh`: helper script for checking background worker metadata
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

`codexs` starts the supervisor session without approval prompts or sandboxing by passing `--dangerously-bypass-approvals-and-sandbox` to `codex`.

The initial prompt includes the current directory name and start time so sessions are easier to distinguish in Codex session selectors. Override the label with `CODEXS_TITLE`:

```bash
CODEXS_TITLE="ecs pagination work" codexs
```

You can also pass the first real task directly so it becomes part of the initial prompt:

```bash
codexs "Fix the API pagination bug and add focused tests"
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

The helper passes the standard worker prompt automatically, attaches the worker result schema when it is available, and starts workers without approval prompts or sandboxing by passing `--dangerously-bypass-approvals-and-sandbox` to `codex exec`. Use a separate worktree only when the supervisor judges that isolation is worth it.

If `--output` is omitted, the helper writes the worker's final result to a generated file under `.codex-supervisor/`.

## Launch A Background Worker

For long-running tasks:

```bash
/home/joshua/codex-customizations/spawn-worker.sh \
  --cwd "$PWD" \
  --background \
  --job-name long-investigation \
  --task "Investigate <specific long-running task here>"
```

Check status later:

```bash
/home/joshua/codex-customizations/worker-status.sh \
  --cwd "$PWD" \
  --job-id long-investigation
```
