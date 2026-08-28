#!/usr/bin/env bash
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_dir=$(CDPATH= cd -- "$script_dir/.." && pwd)

# shellcheck source=../lib/path_setup.sh
. "$repo_dir/lib/path_setup.sh"

config_file=${1:-"$repo_dir/config/profile_paths.toml"}
status=0

report_dir() {
  local raw_dir=$1
  local dir
  dir=$(path_expand_tilde "$raw_dir")
  dir=$(path_normalize_dir "$dir") || return 0
  if [ ! -d "$dir" ]; then
    printf 'absent   %s\n' "$dir"
    return 0
  fi
  if path_contains "$dir"; then
    printf 'ok       %s\n' "$dir"
  else
    printf 'missing  %s\n' "$dir"
    status=1
  fi
}

while IFS= read -r raw_dir; do
  report_dir "$raw_dir"
done < <(path_toml_array prepend "$config_file")

while IFS= read -r raw_dir; do
  report_dir "$raw_dir"
done < <(path_toml_array append "$config_file")

exit "$status"
