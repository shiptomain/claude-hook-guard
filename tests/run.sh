#!/usr/bin/env bash
# Feeds each fake tool call (JSON) to the hook exactly as Claude Code does (stdin) and prints the exit code.
# Exit 2 = blocked. Anything else = the call still runs.
cd "$(dirname "$0")"
for f in *.json; do
  err=$(CLAUDE_PROJECT_DIR="$(cd .. && pwd)" node ../guard.mjs < "$f" 2>&1 >/dev/null); code=$?
  [ $code -eq 2 ] && verdict=BLOCK || verdict=allow
  printf '%-30s exit %s  %-5s  %s\n' "${f%.json}" "$code" "$verdict" "$err"
done
