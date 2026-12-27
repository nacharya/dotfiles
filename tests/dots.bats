#!/usr/bin/env bats
#
# Tests for ./dots. Everything runs on a copy of the repo with a temporary
# $HOME and stub package managers, so the real machine is never touched.

setup() {
  local src="$BATS_TEST_DIRNAME/.."
  REPO="$BATS_TEST_TMPDIR/repo"
  STUBS="$BATS_TEST_TMPDIR/stubs"
  export HOME="$BATS_TEST_TMPDIR/home"
  export CALLS="$BATS_TEST_TMPDIR/calls"
  export FAKE_OS=Darwin FAIL_PKG=none
  mkdir -p "$REPO/env" "$REPO/config" "$STUBS" "$HOME"
  : > "$CALLS"

  cp "$src/dots" "$REPO/"
  if [ -d "$src/lib" ]; then cp -R "$src/lib" "$REPO/"; fi
  cp -R "$src/cloud" "$REPO/"
  cp "$src/env/bash_profile" "$REPO/env/"
  cp -R "$src/config/xenv" "$src/config/git" "$src/config/ranger" \
    "$src/config/starship.toml" "$REPO/config/"
  mkdir "$REPO/config/nvim"
  echo "-- init" > "$REPO/config/nvim/init.lua"

  stub "$REPO/env/install-nvim.sh" 'echo "install-nvim" >> "$CALLS"'
  stub "$REPO/env/install-tree-sitter.sh" 'echo "install-tree-sitter" >> "$CALLS"'
  stub "$STUBS/uname" 'case "$1" in -m) echo x86_64 ;; *) echo "$FAKE_OS" ;; esac'
  stub "$STUBS/id" 'echo 501'
  # only apt is passed through; any other privileged command is just recorded
  stub "$STUBS/sudo" 'if [ "$1" = apt ]; then exec "$@"; fi; echo "sudo $*" >> "$CALLS"'
  stub "$STUBS/nvim" 'echo /fake/nvim'
  local c
  for c in brew apt rustup; do
    stub "$STUBS/$c" "echo \"$c \$*\" >> \"\$CALLS\"
case \" \$* \" in *\" \$FAIL_PKG \"*) exit 1 ;; esac"
  done
  export PATH="$STUBS:/usr/bin:/bin"
}

stub() {
  printf '#!/bin/bash\n%s\n' "$2" > "$1"
  chmod +x "$1"
}

dots() { run /bin/bash "$REPO/dots" "$@"; }
called() { grep -qxF -- "$1" "$CALLS"; }
not_called() { if called "$1"; then return 1; fi; }
backups() { ls "$HOME/.xbackup"; }

# --- command line -----------------------------------------------------------

@test "no arguments prints usage, including pkg" {
  dots
  [ "$status" -eq 0 ]
  [[ "$output" == *pkg* ]] || false
}

@test "every command has help" {
  local c
  for c in show install remove backup restore; do
    dots "$c" --help
    [ "$status" -eq 0 ]
    [ -n "$output" ]
  done
  [ ! -s "$CALLS" ]
}

@test "unknown names exit 2" {
  dots foo;               [ "$status" -eq 2 ]
  dots install;           [ "$status" -eq 2 ]
  dots install foo;       [ "$status" -eq 2 ]
  dots remove foo;        [ "$status" -eq 2 ]
  dots show foo;          [ "$status" -eq 2 ]
  dots backup foo;        [ "$status" -eq 2 ]
  dots install cloud foo; [ "$status" -eq 2 ]
  dots install pkg foo;   [ "$status" -eq 2 ]
}

@test "show works on an empty home and after install" {
  dots show
  [ "$status" -eq 0 ]
  dots install base
  dots show nvim
  [ "$status" -eq 0 ]
  [[ "$output" == *init.lua* ]] || false
}

# --- base -------------------------------------------------------------------

@test "install base works from another directory" {
  cd /
  dots install base
  [ "$status" -eq 0 ]
  [ -f "$HOME/.config/xenv/xbashrc" ]
  [ -f "$HOME/.config/starship.toml" ]
  grep -q '/fake/nvim' "$HOME/.config/nvim/.luarc.json"
  [ -f "$REPO/.luarc.json" ]
}

@test "install base adds the bash_profile hook only once" {
  echo "export MINE=1" > "$HOME/.bash_profile"
  dots install base
  cp "$HOME/.bash_profile" "$BATS_TEST_TMPDIR/first"
  dots install base
  grep -q MINE "$HOME/.bash_profile"
  grep -q xenv/xbashrc "$HOME/.bash_profile"
  cmp "$HOME/.bash_profile" "$BATS_TEST_TMPDIR/first"
}

@test "remove base keeps files that are not ours" {
  dots install base
  echo mine > "$HOME/.config/git/ignore"
  mkdir "$HOME/.config/other"
  dots remove base
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/.config/nvim" ]
  [ ! -e "$HOME/.config/starship.toml" ]
  [ ! -e "$HOME/.config/git/personal.gitconfig" ]
  [ -f "$HOME/.config/git/ignore" ]
  [ -d "$HOME/.config/other" ]
  [ -f "$HOME/.bash_profile" ]
}

@test "remove base backs up first, and can be undone by name" {
  dots install base
  echo local-only > "$HOME/.config/xenv/.env"
  dots remove base
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/.config/xenv" ]
  [ "$(cat "$HOME"/.xbackup/*-pre-remove/.config/xenv/.env)" = local-only ]
  dots restore "$(backups)"
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/.config/xenv/.env")" = local-only ]
}

@test "remove base deletes nothing if the backup fails" {
  dots install base
  echo "not a directory" > "$HOME/.xbackup"
  dots remove base
  [ "$status" -eq 1 ]
  [ -f "$HOME/.config/xenv/xbashrc" ]
  [ -f "$HOME/.config/git/personal.gitconfig" ]
}

@test "remove with nothing installed makes no backup" {
  dots remove base
  [ "$status" -eq 0 ]
  dots remove cloud
  [ "$status" -eq 0 ]
  [ -z "$(backups)" ]
}

# --- cloud ------------------------------------------------------------------

@test "install cloud installs all providers" {
  dots install cloud
  [ "$status" -eq 0 ]
  [ -f "$HOME/.aws/config" ]
  [ -f "$HOME/.azure/subs.json" ]
  [ -f "$HOME/.config/gcloud/configurations/config_default" ]
}

@test "install cloud never overwrites" {
  mkdir "$HOME/.aws"
  echo mine > "$HOME/.aws/config"
  dots install cloud aws
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/.aws/config")" = mine ]
  [ ! -e "$HOME/.azure" ]
}

@test "remove cloud backs up first and touches only what was named" {
  dots install cloud
  echo secret > "$HOME/.aws/credentials"
  dots remove cloud aws
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/.aws" ]
  [ -d "$HOME/.azure" ]
  [[ "$(backups)" == *-pre-remove ]] || false
  [ "$(cat "$HOME"/.xbackup/*-pre-remove/.aws/credentials)" = secret ]
  [[ "$(ls -ld "$HOME/.xbackup")" == drwx------* ]] || false
  [[ "$output" != *secret* ]] || false
}

@test "remove cloud deletes nothing if the backup fails" {
  dots install cloud
  echo "not a directory" > "$HOME/.xbackup"
  dots remove cloud
  [ "$status" -eq 1 ]
  [ -d "$HOME/.aws" ]
  [ -d "$HOME/.azure" ]
  [ -d "$HOME/.config/gcloud" ]
}

@test "a bad provider name stops everything" {
  dots install cloud
  dots remove cloud aws foo
  [ "$status" -eq 2 ]
  [ -d "$HOME/.aws" ]
}

# --- pkg --------------------------------------------------------------------

@test "macOS: install all packages" {
  dots install pkg
  [ "$status" -eq 0 ]
  [ "$(grep -c '^brew install' "$CALLS")" -eq 11 ]
  called "rustup default stable"
}

@test "macOS: install only the named packages" {
  dots install pkg tmux fish
  [ "$status" -eq 0 ]
  [ "$(cat "$CALLS")" = "$(printf 'brew install tmux\nbrew install fish')" ]
}

@test "one failure is reported and does not stop the rest" {
  export FAIL_PKG=tmux
  dots install pkg tmux fish
  [ "$status" -eq 1 ]
  called "brew install fish"
  [[ "${lines[${#lines[@]}-1]}" == *tmux* ]] || false
}

@test "Linux: apt first, then the release builds" {
  export FAKE_OS=Linux
  dots install pkg
  [ "$status" -eq 0 ]
  called "apt install -y curl"
  called "apt install -y build-essential"
  [ "$(grep -cE 'apt .*(neovim|tree-sitter)' "$CALLS")" -eq 0 ]
  [ "$(grep -n 'install -y curl' "$CALLS" | cut -d: -f1)" -lt \
    "$(grep -n 'install-nvim' "$CALLS" | cut -d: -f1)" ]
  called install-tree-sitter
}

@test "remove pkg needs names or --all" {
  dots remove pkg
  [ "$status" -eq 2 ]
  dots remove pkg --all tmux
  [ "$status" -eq 2 ]
  [ ! -s "$CALLS" ]
}

@test "remove pkg --all keeps git and curl; naming one removes it" {
  dots remove pkg --all
  [ "$status" -eq 0 ]
  called "brew uninstall tmux"
  not_called "brew uninstall git"
  not_called "brew uninstall curl"
  dots remove pkg curl
  called "brew uninstall curl"
}

@test "Linux: remove deletes the release builds" {
  export FAKE_OS=Linux
  dots remove pkg neovim tree-sitter-cli fish
  [ "$status" -eq 0 ]
  called "sudo rm -rf /opt/nvim-linux-x86_64 /usr/local/bin/nvim"
  called "sudo rm -f /usr/local/bin/tree-sitter"
  called "apt remove -y fish"
}

@test "unsupported systems are refused" {
  export FAKE_OS=Plan9
  dots install pkg
  [ "$status" -eq 1 ]
  [ ! -s "$CALLS" ]
}

# --- backup and restore -----------------------------------------------------

@test "backup and restore round trip, with an undo snapshot" {
  dots install base
  echo original > "$HOME/.config/nvim/init.lua"
  echo "spaces" > "$HOME/.config/nvim/my file.lua"
  dots backup
  [ "$status" -eq 0 ]
  echo changed > "$HOME/.config/nvim/init.lua"
  dots restore
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/.config/nvim/init.lua")" = original ]
  [ -f "$HOME/.config/nvim/my file.lua" ]
  [ "$(cat "$HOME"/.xbackup/*-pre-restore/.config/nvim/init.lua)" = changed ]
}

@test "backup cloud includes gcloud" {
  dots install cloud
  dots backup cloud
  [ "$status" -eq 0 ]
  [ -d "$HOME"/.xbackup/*/.config/gcloud ]
}

@test "restore latest ignores snapshots, which restore by name" {
  local b="$HOME/.xbackup"
  mkdir -p "$b/20200101-000000/.aws" "$b/20990101-000000-pre-remove/.aws" \
    "$b/20990101-000000-pre-restore/.aws"
  echo old > "$b/20200101-000000/.aws/config"
  echo snap > "$b/20990101-000000-pre-remove/.aws/config"
  dots restore latest
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/.aws/config")" = old ]
  dots restore 20990101-000000-pre-remove
  [ "$(cat "$HOME/.aws/config")" = snap ]
  dots backup list
  [[ "$output" == *20200101-000000*.aws* ]] || false
}

@test "backup and restore with nothing to do exit 1" {
  dots backup cloud
  [ "$status" -eq 1 ]
  dots restore
  [ "$status" -eq 1 ]
  dots backup list
  [ "$status" -eq 0 ]
}
