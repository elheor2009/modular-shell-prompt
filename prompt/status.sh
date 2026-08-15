#!/usr/bin/env bash
# Prompt segments: user, trimmed path, git, and last exit code.

prompt_segment_user() {
  printf '%s@%s' "${USER:-user}" "${HOSTNAME:-host}"
}

# Drop leading components until the path fits the configured depth.
prompt_trim_path() {
  local path="$1"
  local limit="$2"
  local result="$path"
  local trimmed=0
  local guard=0
  local slashes
  while [ "$guard" -lt 32 ]; do
    guard=$((guard + 1))
    slashes="${result//[!\/]/}"
    if [ "${#slashes}" -le "$limit" ]; then
      break
    fi
    result="${result#*/}"
    trimmed=1
  done
  if [ "$trimmed" -eq 1 ]; then
    printf '.../%s' "$result"
  else
    printf '%s' "$result"
  fi
}

prompt_segment_path() {
  local dir="$PWD"
  local limit
  case "$dir" in
    "$HOME") dir="~" ;;
    "$HOME"/*) dir="~${dir#"$HOME"}" ;;
  esac
  limit="$(prompt_config_get max_path_depth 3)"
  case "$limit" in
    ''|*[!0-9]*) limit=3 ;;
  esac
  printf '%s' "$(prompt_trim_path "$dir" "$limit")"
}

prompt_segment_git() {
  local branch
  branch="$(prompt_git_segment)"
  if [ -z "$branch" ]; then
    return 0
  fi
  prompt_paint magenta "$branch"
}

prompt_segment_exit() {
  local code="$1"
  if [ "$code" -eq 0 ]; then
    return 0
  fi
  if [ "$(prompt_config_get show_exit_code 1)" != "1" ]; then
    return 0
  fi
  prompt_paint red "exit ${code}"
}

prompt_update_ps1() {
  local code="$?"
  local user path git_part exit_part
  user="$(prompt_paint green "$(prompt_segment_user)")"
  path="$(prompt_paint blue "$(prompt_segment_path)")"
  git_part="$(prompt_segment_git)"
  exit_part="$(prompt_segment_exit "$code")"
  PS1="$(prompt_join "$user" "$path" "$git_part" "$exit_part") $ "
}

case "${PROMPT_COMMAND:-}" in
  *prompt_update_ps1*) ;;
  "") PROMPT_COMMAND="prompt_update_ps1" ;;
  *) PROMPT_COMMAND="prompt_update_ps1;${PROMPT_COMMAND}" ;;
esac
