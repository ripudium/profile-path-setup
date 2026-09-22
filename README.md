# profile-path-setup

A small login-profile setup for local bin directories. It reads a TOML list, adds only directories that exist, and keeps PATH free of duplicate entries.

## What it does

- Sources `lib/path_setup.sh` from `.profile`.
- Reads `config/profile_paths.toml`.
- Prepends and appends entries in the order written.
- Expands a leading `~/` using `$HOME`.
- Skips missing directories instead of adding dead PATH entries.
- Removes empty PATH segments after the update.

## Usage

Copy or link `.profile` into your home directory, then adjust the TOML config:

```toml
prepend = ["~/bin", "~/.local/bin"]
append = ["/opt/homebrew/bin"]
```

Open a new login shell and inspect the result:

```sh
printf '%s\n' "$PATH" | tr ':' '\n'
./bin/path-audit.sh
```

The audit prints one line per configured directory:

```text
ok       /home/you/bin
absent   /opt/homebrew/bin
missing  /home/you/.local/bin
```

`missing` means the directory exists but is not on PATH; `absent` means it was not created on this machine.

## Edge cases

- Entries are matched as whole PATH elements, not substrings.
- A trailing slash is removed before comparison, except for `/`.
- Re-running the profile does not duplicate an existing entry.
- Empty PATH segments are trimmed after config is applied.

## Limitations

The TOML reader is deliberately small: it expects each `prepend` or `append` array on one line and only reads double-quoted strings. It is meant for a personal profile, not as a general TOML parser.

## Tests

```sh
./tests/test_profile_paths.sh
```
