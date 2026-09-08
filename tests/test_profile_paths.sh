#!/usr/bin/env bash
set -u

repo_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/path_setup.sh
. "$repo_dir/lib/path_setup.sh"

failures=0
pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; failures=$((failures + 1)); }

tmp_root=$(mktemp -d)
trap 'rm -rf "$tmp_root"' EXIT
mkdir -p "$tmp_root/bin" "$tmp_root/extra"

PATH="/usr/bin:/bin"
export PATH

if path_prepend "$tmp_root/bin"; then pass "prepend existing dir"; else fail "prepend existing dir"; fi
if [ "${PATH%%:*}" = "$tmp_root/bin" ]; then pass "prepend puts dir first"; else fail "prepend puts dir first"; fi
if path_prepend "$tmp_root/bin"; then pass "prepend is idempotent"; else fail "prepend is idempotent"; fi
count=$(printf '%s' "$PATH" | tr ':' '\n' | grep -c -F "$tmp_root/bin" || true)
if [ "$count" -eq 1 ]; then pass "no duplicate entry"; else fail "no duplicate entry"; fi
if path_prepend "$tmp_root/absent"; then fail "absent dir rejected"; else pass "absent dir rejected"; fi
if path_append "$tmp_root/extra"; then pass "append existing dir"; else fail "append existing dir"; fi
if [ "${PATH##*:}" = "$tmp_root/extra" ]; then pass "append puts dir last"; else fail "append puts dir last"; fi

cat > "$tmp_root/profile_paths.toml" <<EOF
prepend = ["$tmp_root/bin"]
append = ["$tmp_root/extra"]
EOF
PATH="/usr/bin:/bin"
export PATH
if path_apply_config "$tmp_root/profile_paths.toml"; then pass "apply config"; else fail "apply config"; fi
if path_contains "$tmp_root/bin" && path_contains "$tmp_root/extra"; then pass "config entries loaded"; else fail "config entries loaded"; fi

PATH=":/usr/bin::/bin:"
export PATH
path_trim_empty
if [ "$PATH" = "/usr/bin:/bin" ]; then pass "trim empty entries"; else fail "trim empty entries"; fi

if [ "$failures" -eq 0 ]; then
  printf 'all tests passed\n'
else
  printf '%s test(s) failed\n' "$failures"
  exit 1
fi
