#!/usr/bin/env bash
# Core helpers: config lookup, colour codes, and segment joining.

PROMPT_MODULE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Read a single string value from prompt.toml, falling back when absent.
prompt_config_get() {
  local key="$1"
  local fallback="$2"
  local file value
  file="${PROMPT_MODULE_DIR}/prompt.toml"
  if [ ! -r "$file" ]; then
    printf '%s' "$fallback"
    return 0
  fi
  value="$(sed -n "s/^[[:space:]]*${key}[[:space:]]*=[[:space:]]*\"\(.*\)\"[[:space:]]*$/\1/p" "$file" | head -n 1)"
  if [ -n "$value" ]; then
    printf '%s' "$value"
  else
    printf '%s' "$fallback"
  fi
}

prompt_color() {
  local name="$1"
  case "$name" in
    red) printf '31' ;;
    green) printf '32' ;;
    yellow) printf '33' ;;
    blue) printf '34' ;;
    magenta) printf '35' ;;
    cyan) printf '36' ;;
    *) printf '0' ;;
  esac
}

# Wrap text in escapes that readline will not count towards line width.
prompt_paint() {
  local colour
  local text="$2"
  if [ -z "$text" ]; then
    return 0
  fi
  colour="$(prompt_color "$1")"
  printf '\001\e[%sm\002%s\001\e[0m\002' "$colour" "$text"
}

# Join non-empty segments with the configured separator.
prompt_join() {
  local out=""
  local part
  for part in "$@"; do
    if [ -z "$part" ]; then
      continue
    fi
    if [ -z "$out" ]; then
      out="$part"
    else
      out="${out}${PROMPT_SEPARATOR}${part}"
    fi
  done
  printf '%s' "$out"
}

PROMPT_SEPARATOR="$(prompt_config_get separator ' ')"
PROMPT_GIT_ENABLED="$(prompt_config_get git_enabled 1)"
