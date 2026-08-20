# shellcheck shell=bash
# PATH helpers for local bin directories. Source from a login profile.

path_expand_tilde() {
  case ${1:-} in
    "~") printf '%s\n' "${HOME:-}" ;;
    "~/"*) printf '%s/%s\n' "${HOME:-}" "${1#~/}" ;;
    *) printf '%s\n' "${1:-}" ;;
  esac
}

path_normalize_dir() {
  dir=${1:-}
  [ -n "$dir" ] || return 1
  while [ "$dir" != "/" ] && [ "${dir%/}" != "$dir" ]; do
    dir=${dir%/}
  done
  printf '%s\n' "$dir"
}

path_contains() {
  needle=${1:-}
  [ -n "$needle" ] || return 1
  case ":${PATH:-}:" in
    *":$needle:"*) return 0 ;;
    *) return 1 ;;
  esac
}

path_prepend() {
  dir=$(path_expand_tilde "${1:-}")
  dir=$(path_normalize_dir "$dir") || return 1
  [ -d "$dir" ] || return 1
  path_contains "$dir" && return 0
  if [ -n "${PATH:-}" ]; then
    PATH="$dir:$PATH"
  else
    PATH="$dir"
  fi
  export PATH
}

path_append() {
  dir=$(path_expand_tilde "${1:-}")
  dir=$(path_normalize_dir "$dir") || return 1
  [ -d "$dir" ] || return 1
  path_contains "$dir" && return 0
  if [ -n "${PATH:-}" ]; then
    PATH="$PATH:$dir"
  else
    PATH="$dir"
  fi
  export PATH
}

path_trim_empty() {
  old_path=${PATH:-}
  new_path=
  old_ifs=$IFS
  IFS=:
  for entry in $old_path; do
    [ -n "$entry" ] || continue
    if [ -z "$new_path" ]; then
      new_path=$entry
    else
      new_path="$new_path:$entry"
    fi
  done
  IFS=$old_ifs
  PATH=$new_path
  export PATH
}

path_toml_array() {
  key=${1:-}
  file=${2:-}
  [ -n "$key" ] && [ -f "$file" ] || return 1
  awk -v key="$key" '
    $0 ~ "^[[:space:]]*" key "[[:space:]]*=" {
      line = $0
      sub(/^[^=]*=[[:space:]]*\[/, "", line)
      sub(/\].*$/, "", line)
      while (match(line, /"[^"]*"/)) {
        print substr(line, RSTART + 1, RLENGTH - 2)
        line = substr(line, RSTART + RLENGTH)
      }
    }
  ' "$file"
}

path_apply_config() {
  config_file=${1:-}
  [ -f "$config_file" ] || return 0
  while IFS= read -r raw_dir; do
    path_prepend "$raw_dir" || true
  done < <(path_toml_array prepend "$config_file")
  while IFS= read -r raw_dir; do
    path_append "$raw_dir" || true
  done < <(path_toml_array append "$config_file")
  path_trim_empty
}
