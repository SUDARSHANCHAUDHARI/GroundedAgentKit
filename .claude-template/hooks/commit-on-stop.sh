#!/usr/bin/env bash
# Adapted from anthropics/cwc-long-running-agents (Apache-2.0).
# Commit tracked changes at session end so work survives restarts.
# `commit -am` on purpose: ephemeral artifacts (screenshots, logs, build/)
# shouldn't land in history. Agent must `git add` new source files itself.
#
# NOTE: this runs git directly (not via the Bash tool), so your global
# git-identity-guard does NOT gate it. Make sure the repo's user.email is
# correct before enabling long unattended runs. Fails silently otherwise.
if git rev-parse --git-dir >/dev/null 2>&1; then
  if ! git diff --quiet || ! git diff --cached --quiet; then
    branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
    # Never auto-commit onto main/master (matches your main-commit-guard policy).
    case "$branch" in
      main|master) exit 0 ;;
    esac
    git commit -am "chore: session checkpoint $(date '+%Y-%m-%d %H:%M')" >/dev/null 2>&1
  fi
fi
exit 0
