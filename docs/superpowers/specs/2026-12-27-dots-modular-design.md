# Modular `dots` script: design

Date: 2026-12-27. Status: approved.

## Goal

Split the 504-line `dots` script into small modules, and give the `cloud` and
`pkg` components clear, consistent commands. Existing `base`, `backup` and
`restore` commands keep their syntax, and existing backups still restore.

## Structure

| File | Responsibility |
|---|---|
| `dots` | Resolve the repo path, source `lib/`, parse arguments, dispatch, usage |
| `lib/common.sh` | Logging, errors, OS detection, shared paths |
| `lib/base.sh` | Install, remove and show configs; generate `.luarc.json` |
| `lib/cloud.sh` | Provider table; install, remove and show |
| `lib/pkg.sh` | Package list; brew and apt handling |
| `lib/backup.sh` | Create, list, verify and restore backups |
| `tests/dots.bats` | Behaviour tests |

Modules only define functions and constants; sourcing one has no side effects.
All repo paths are absolute, so `dots` works from any directory. The code runs on
bash 3.2 (no associative arrays) and passes `shellcheck`.

## Commands

```
dots show    [base|cloud|pkg|<config>] [name...]   default: all components
dots install base
dots install cloud [aws|azure|gcloud ...]          default: all
dots install pkg   [name...]                       default: all
dots remove  base
dots remove  cloud [aws|azure|gcloud ...]          default: all
dots remove  pkg   <name...> | --all
dots backup  [base|cloud|all|list]                 default: base
dots restore [latest|<backup name>]                default: latest
```

`<config>` is one of today's names, such as `nvim` or `tmux`. Every command
accepts `-h` and `--help`. `dots` with no arguments prints usage and exits 0.

## Cloud

One table drives install, remove, show and backup:

| Provider | Source | Destination |
|---|---|---|
| aws | `cloud/aws` | `~/.aws` |
| azure | `cloud/azure` | `~/.azure` |
| gcloud | `cloud/gcloud` | `~/.config/gcloud` |

- **install** copies a provider only if its destination does not exist; otherwise
  it reports that it skipped it.
- **remove** first backs up the selected providers to
  `~/.xbackup/<date>-pre-remove/`. If that backup fails, nothing is deleted.
  Like `-pre-restore`, these are restored only when named, so `restore latest`
  keeps its meaning.
- **show** lists each provider as installed or missing. It never prints file
  contents.
- `~/.xbackup` is set to mode 700, because it can hold credentials.

## Packages

The package list is unchanged: git, tmux, neovim, tree-sitter-cli, fish, curl,
kitty, rustup, golang, kubectl, ranger. Names outside it are rejected before
anything runs.

- **macOS:** `brew install` / `brew uninstall`.
- **Linux:** apt, except neovim and tree-sitter-cli, which use the existing
  `env/install-*.sh` scripts. `build-essential` is installed alongside
  tree-sitter-cli. Removing these two deletes `/opt/nvim-linux-<arch>` and the
  matching `/usr/local/bin` entry; `build-essential` stays.
- `rustup default stable` runs only when rustup is among the packages installed.
- One failed package does not stop the rest. Failures are listed at the end.
- `remove pkg` with no names prints help and exits 2.
- `remove pkg --all` keeps git and curl, since this repo and its installers need
  them. They can still be removed by name.
- **show** lists each package as installed or missing.

## Base

- Install behaves as it does today.
- Remove first backs up to `~/.xbackup/<date>-pre-remove/`, as cloud does. If that
  fails, nothing is deleted.
- Remove deletes what install created, now including `~/.config/starship.toml`.
  In the shared `~/.config/git`, only files that come from this repo are deleted.
  `~/.bash_profile` is left alone, as today.

## Errors

Errors go to stderr. Exit codes: 0 success, 1 an operation failed, 2 bad usage
(including unknown commands, components, providers and packages).

## Removed

`install_ohmyfish`, which is never called.

## Testing

`tests/dots.bats` uses a temporary `$HOME` and fake `brew`, `apt`, `sudo`,
`rustup` and `uname`, so it never touches the real machine. It covers:

- base install and remove, including an unrelated file in `~/.config/git`
- cloud install, skip, single provider, and backup before remove
- pkg selection, partial failure, `--all`, and both operating systems
- backup and restore round trip, including a backup in today's layout
- exit codes, and running from another directory

A `make test` target runs `shellcheck` and `bats`. The Dockerfile build remains
the integration test. `README.md` and `CLAUDE.md` are updated to match.
