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
./dots < commands > < components >
./dots [ show | install | remove | backup | restore ] [ cloud | base | pkg ]
Commands:
         show
         install
         remove
         backup   [ base | cloud | all | list ]  -> ~/.xbackup/YYYYMMDD-HHMMSS/
         restore  [ latest | YYYYMMDD-HHMMSS ]
Components:
         cloud
         base

```

## Usage

To install the base packages needed
```bash
% ./dots install pkg
```

To install the base components
```bash
% ./dots install base
```

To back up the installed base components (`~/.config/<each repo config>`,
`~/.bash_profile`, `~/.gitconfig`) into a dated folder `~/.xbackup/YYYYMMDD-HHMMSS/`
```bash
% ./dots backup            # same as: ./dots backup base
% ./dots backup cloud      # ~/.aws, ~/.azure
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

To remove the base components
```bash
% ./dots remove base
```

## Cloud

To setup the basic cloud rc files for AWS, Azure and GCP
```bash
% ./dots install cloud
```
