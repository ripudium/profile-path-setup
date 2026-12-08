#!/usr/bin/env bash
set -u

repo_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/path_setup.sh
. "$repo_dir/lib/path_setup.sh"

tmp_root=$(mktemp -d)
trap 'rm -rf "$tmp_root"' EXIT
mkdir -p "$tmp_root/present"

PATH="/usr/bin:/bin"
export PATH

if path_prepend "$tmp_root/absent"; then
  printf 'FAIL absent dir was added\n'
  exit 1
fi
if printf '%s' "$PATH" | tr ':' '\n' | grep -F -x "$tmp_root/absent"; then
  printf 'FAIL absent dir found in PATH\n'
  exit 1
fi
if ! path_prepend "$tmp_root/present"; then
  printf 'FAIL present dir was not added\n'
  exit 1
fi
printf 'ok absent dir guard\n'
