#!/usr/bin/env bash
# Git segment: branch name plus a marker for tracked modifications.

prompt_git_branch() {
  local branch
  if branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null)"; then
    printf '%s' "$branch"
    return 0
  fi
  git rev-parse --short HEAD 2>/dev/null
}

prompt_git_dirty() {
  local status
  status="$(git status --porcelain --untracked-files=no 2>/dev/null)" || return 0
  if [ -n "$status" ]; then
    printf '*'
  fi
}

# Full segment text, or nothing when git is off or the directory is untracked.
prompt_git_segment() {
  if [ "${PROMPT_GIT_ENABLED:-1}" != "1" ]; then
    return 0
  fi
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
  local branch dirty
  branch="$(prompt_git_branch)"
  if [ -z "$branch" ]; then
    return 0
  fi
  dirty="$(prompt_git_dirty)"
  printf '%s%s' "$branch" "$dirty"
}
