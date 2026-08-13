# shellcheck shell=bash
# Login-shell entry point for local PATH setup.

_profile_source=${BASH_SOURCE[0]:-$0}
_profile_dir=$(CDPATH= cd -- "$(dirname -- "$_profile_source")" && pwd)
_profile_config=${PROFILE_PATH_CONFIG:-"$_profile_dir/config/profile_paths.toml"}

# shellcheck source=lib/path_setup.sh
. "$_profile_dir/lib/path_setup.sh"
path_apply_config "$_profile_config"

unset _profile_source _profile_dir _profile_config
