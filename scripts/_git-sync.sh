#!/bin/bash
# makemerich - Shared git sync helper (sourced, not executed)
#
# Purpose: keep local main and origin/main in step. Rebases local commits onto
#          origin/main when the remote moved, then pushes.
# Usage:   source scripts/_git-sync.sh; git_sync_and_push || handle_failure
#          Sourced by session.sh and daily-update.sh after their commit step.
# Files:   touches no data files; rewrites only unpushed local commits.
#
# Why: other writers merge PRs into main on GitHub (backlog triage). A bare
# `git push` is rejected from the first such merge onwards, and the pipeline
# went 51 days without publishing (2026-10-29 to 2026-12-19).

GIT_SYNC_NETWORK_TIMEOUT_SECONDS=60

# Prints one line describing the outcome. Returns 0 when local main and
# origin/main are in step afterwards, non-zero otherwise.
git_sync_and_push() {
  local current_branch commits_behind commits_ahead

  current_branch=$(git rev-parse --abbrev-ref HEAD)
  if [ "$current_branch" != "main" ]; then
    echo "git-sync: on branch '$current_branch', expected main, nothing pushed"
    return 1
  fi

  if ! timeout "$GIT_SYNC_NETWORK_TIMEOUT_SECONDS" git fetch --quiet origin main; then
    echo "git-sync: fetch from origin failed"
    return 1
  fi

  commits_behind=$(git rev-list --count HEAD..origin/main)
  if [ "$commits_behind" -gt 0 ]; then
    if ! git rebase --quiet origin/main; then
      # A half-finished rebase would poison every later scheduled run.
      git rebase --abort 2>/dev/null || true
      echo "git-sync: rebase onto origin/main failed ($commits_behind remote commits), local main left as it was"
      return 1
    fi
  fi

  commits_ahead=$(git rev-list --count origin/main..HEAD)
  if [ "$commits_ahead" -eq 0 ]; then
    echo "git-sync: nothing to push (pulled $commits_behind)"
    return 0
  fi

  if ! timeout "$GIT_SYNC_NETWORK_TIMEOUT_SECONDS" git push --quiet origin main; then
    echo "git-sync: push of $commits_ahead commits failed"
    return 1
  fi

  echo "git-sync: pushed $commits_ahead, pulled $commits_behind"
}
