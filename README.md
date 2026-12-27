# dotfiles

dot files for commonly used software programs and working environment primarily
around command line and some software programs that have been very useful

## Components

- cloud
  - aws, azure, gcp

- environments
  - git
  - go
  - Python3
  - Rust
  - bash
  - fish

- terminals
  - kitty
  - tmux

- editors
  - neovim
  - VSCode

- browsers
  - chrome
  - firefox
  - arc

## OS Platforms

- Linux ( Ubuntu24.04+, Debian12+ )
- Windows 12 Pro+ with WSLv2
- Mac OSX  ( Sonoma+ )

## Installation

Use the dots scripts attached to install , show and remove the components

```bash
% ./dots --help
Usage: dots <command> [component] [name...]

Commands:
  show     [base|cloud|pkg|<config>]    what is installed (default: everything)
  install  base|cloud|pkg [name...]     install a component, or parts of it
  remove   base|cloud|pkg [name...]     remove a component, or parts of it
  backup   [base|cloud|all|list]        save to ~/.xbackup/<date>/ (default: base)
  restore  [latest|<backup name>]       put a backup back (default: latest)

Components:
  base     configs in ~/.config, and the ~/.bash_profile hook
  cloud    cloud CLI configs: aws azure gcloud
  pkg      command-line tools, from Homebrew or apt

Run 'dots <command> --help' for details.
```

## Usage

To install the packages needed (Homebrew on macOS, apt on Linux). Failures are
listed at the end and the command exits non-zero
```bash
% ./dots install pkg              # all of them
% ./dots install pkg tmux fish    # just these
% ./dots show pkg                 # what is installed
```

To remove packages (`--all` keeps git and curl; name them to remove them)
```bash
% ./dots remove pkg tmux fish
% ./dots remove pkg --all
```

To install the base components
```bash
% ./dots install base
```

To back up the installed base components (`~/.config/<each repo config>`,
`~/.bash_profile`, `~/.gitconfig`) into a dated folder `~/.xbackup/YYYYMMDD-HHMMSS/`
```bash
% ./dots backup            # same as: ./dots backup base
% ./dots backup cloud      # ~/.aws, ~/.azure, ~/.config/gcloud
% ./dots backup all        # base + cloud
% ./dots backup list       # show backups and what each holds
```

To restore a backup (each path it holds is replaced; the current files are
saved first to `~/.xbackup/<date>-pre-restore/`, so a restore can be undone)
```bash
% ./dots restore                    # latest backup
% ./dots restore 20261208-202010    # a specific one
```

For a fresh install: back up, remove, install, then copy back local-only
files such as `~/.config/xenv/.env` from the backup
```bash
% ./dots backup && ./dots remove base && ./dots install base
```

To remove the base components. They are first saved to
`~/.xbackup/<date>-pre-remove/`, and the command to undo it is printed
```bash
% ./dots remove base
```

## Cloud

To setup the basic cloud rc files for AWS, Azure and GCP. A provider whose
folder already exists is skipped, never overwritten
```bash
% ./dots install cloud            # aws, azure and gcloud
% ./dots install cloud aws        # just one
% ./dots show cloud
```

To remove them. They are first saved to `~/.xbackup/<date>-pre-remove/`, which
`restore latest` ignores, so restore it by name to undo
```bash
% ./dots remove cloud aws
```
