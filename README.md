# claude-hook-guard

Turn rules from your `AGENTS.md` into **Claude Code hooks that actually block**, and test them with fake tool calls before you trust them.

Built and tested on a real codebase: the Bluesky social app (`bluesky-social/social-app` at `ac6fdc4`), which has a 609-line `AGENTS.md` and no hooks.

## The trap

A `PreToolUse` hook that prints an error and exits **1** does **not** block anything. The error is shown and the tool call still runs. Only **exit 2** blocks, and its stderr goes back to the agent so it can fix course.

| Hook exit code | What happens |
|---|---|
| 0 | Call goes ahead |
| **2** | **Call blocked; stderr goes to the agent** |
| anything else (1, 127, ...) | Error shown, call still runs |

## Test any hook in one line

Feed it a call it should block, then print the exit code:

```bash
echo '{"tool_name":"Bash","tool_input":{"command":"pnpm intl:compile"}}' | node guard.mjs; echo $?
# 2  -> blocked. Anything else -> the call still runs.
```

## What's here

- `guard.mjs`: one hook, three rules taken from the Bluesky app's `AGENTS.md`:
  1. no new files in the legacy `src/view` folder
  2. no new `useMemo`/`useCallback` (React Compiler is on); a `// keep-memo: <reason>` comment on the line above allows one
  3. never run `intl:extract` / `intl:compile` (a nightly CI job owns them)
- `tests/`: 7 fake tool calls and `run.sh`, which feeds each one to the hook exactly as Claude Code does (JSON on stdin)
- `settings.example.json`: how to register the hook

```
$ bash tests/run.sh
01-new-file-in-view            exit 2  BLOCK
02-new-file-in-components      exit 0  allow
03-edit-adds-usecallback       exit 2  BLOCK
04-edit-keeps-existing-memo    exit 0  allow
05-memo-with-reason            exit 0  allow
06-run-intl-compile            exit 2  BLOCK
07-run-typecheck               exit 0  allow
```

Each check took about 30 ms on our test machine.

## Use it on your repo

1. Copy `guard.mjs` to `.claude/hooks/guard.mjs` and swap the three rules for yours.
2. Merge `settings.example.json` into `.claude/settings.json`.
3. Add one fake call per rule to `tests/` (one that should block, one that should pass) and run `bash tests/run.sh` after every change.

Requires Node 18+.

## What hooks don't do

Hooks see one tool call at a time. They can't judge whether a refactor is right or whether tests are meaningful. Keep the rules that are mechanical (paths, commands, patterns) in hooks and the judgment calls in `AGENTS.md`.

## Video

The full walkthrough, including all 7 tests on the real repo: https://youtu.be/8Q9tDN-m2tE (public from 30 Dec 2026)

MIT licence. Not affiliated with Bluesky or Anthropic.
