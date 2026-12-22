#!/usr/bin/env bash
# Runs in a fresh Git Bash login shell and fails if any tool is missing.
fail=0
for c in git node npm claude codex; do
  if v=$("$c" --version 2>&1 | head -1) && command -v "$c" >/dev/null; then
    printf 'ok   %-7s %-30s %s\n' "$c" "$v" "$(command -v "$c")"
  else
    printf 'FAIL %s\n' "$c"; fail=1
  fi
done
n=$(grep -c '>>> win-dev-setup >>>' "$HOME/.bashrc")
[ "$n" = 1 ] && echo "ok   .bashrc block appears once" || { echo "FAIL .bashrc block appears $n times"; fail=1; }
exit $fail
