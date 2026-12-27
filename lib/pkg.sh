# shellcheck shell=bash
#
# pkg: command-line tools, from Homebrew on macOS and apt on Linux.

PKG_LIST="git tmux neovim tree-sitter-cli fish curl kitty rustup golang kubectl ranger"

# On Linux these come from upstream releases (env/install-*.sh): distro
# versions are too old for config/nvim.
PKG_RELEASE_BUILDS="neovim tree-sitter-cli"

# `remove pkg --all` keeps these: this repo and its installers need them.
PKG_KEEP="git curl"

# Exit unless every name is a known package.
pkg_validate() {
  local name
  for name in "$@"; do
    # shellcheck disable=SC2086 # split the list
    in_list "$name" $PKG_LIST ||
      usage_error "unknown package: $name (choose from: $PKG_LIST)"
  done
}

pkg_os() { os_name || die "unsupported system: $(uname -s)"; }

# shellcheck disable=SC2086 # split the list
is_release_build() { in_list "$1" $PKG_RELEASE_BUILDS; }

# --- one package, per system ------------------------------------------------

pkg_install_macos() { brew install "$1"; }
pkg_remove_macos() { brew uninstall "$1"; }

pkg_install_linux() {
  case $1 in
    neovim) "$DOTS_DIR/env/install-nvim.sh" ;;
    tree-sitter-cli)
      # build-essential: the C compiler for the treesitter parsers
      run_root apt install -y build-essential &&
        "$DOTS_DIR/env/install-tree-sitter.sh"
      ;;
    *) run_root apt install -y "$1" ;;
  esac
}

# Undoes what env/install-*.sh created.
pkg_remove_linux() {
  local arch
  case $1 in
    neovim)
      case "$(uname -m)" in
        aarch64 | arm64) arch=arm64 ;;
        *) arch=x86_64 ;;
      esac
      run_root rm -rf "/opt/nvim-linux-$arch" /usr/local/bin/nvim
      ;;
    tree-sitter-cli) run_root rm -f /usr/local/bin/tree-sitter ;;
    *) run_root apt remove -y "$1" ;;
  esac
}

# --- commands ---------------------------------------------------------------

# Print the names with release builds last: their installers need curl from apt.
pkg_install_order() {
  local name
  for name in "$@"; do is_release_build "$name" || echo "$name"; done
  for name in "$@"; do if is_release_build "$name"; then echo "$name"; fi; done
}

# pkg_each <install|remove> <os> <name>...: carry on past failures, then
# report them all.
pkg_each() {
  local action=$1 os=$2 name failed=""
  shift 2
  for name in "$@"; do
    log "==> $action $name"
    if ! "pkg_${action}_${os}" "$name"; then
      failed="$failed $name"
    elif [ "$action $name" = "install rustup" ]; then
      rustup_default || failed="$failed rustup-default-toolchain"
    fi
  done
  [ -z "$failed" ] || die "could not $action:$failed"
}

# Homebrew's rustup is keg-only, so it may not be on PATH yet.
rustup_default() {
  if command -v rustup >/dev/null 2>&1; then
    rustup default stable
  else
    "$(brew --prefix rustup)/bin/rustup" default stable
  fi
}

pkg_install() {
  local os
  # shellcheck disable=SC2086 # split the list
  [ $# -gt 0 ] || set -- $PKG_LIST
  pkg_validate "$@"
  os=$(pkg_os) || exit $?
  # shellcheck disable=SC2046 # names have no spaces
  pkg_each install "$os" $(pkg_install_order "$@")
}

pkg_remove() {
  local os name names=""
  [ $# -gt 0 ] || usage_error "remove pkg needs package names, or --all"
  if [ "$1" = --all ]; then
    [ $# -eq 1 ] || usage_error "use either --all or package names, not both"
    for name in $PKG_LIST; do
      # shellcheck disable=SC2086 # split the list
      in_list "$name" $PKG_KEEP || names="$names $name"
    done
    log "Keeping: $PKG_KEEP (name them to remove them)"
    # shellcheck disable=SC2086 # split the list
    set -- $names
  fi
  pkg_validate "$@"
  os=$(pkg_os) || exit $?
  pkg_each remove "$os" "$@"
}

# The command a package provides, when the name differs.
pkg_command() {
  case $1 in
    neovim) echo nvim ;;
    tree-sitter-cli) echo tree-sitter ;;
    golang) echo go ;;
    *) echo "$1" ;;
  esac
}

pkg_show() {
  local name path
  # shellcheck disable=SC2086 # split the list
  [ $# -gt 0 ] || set -- $PKG_LIST
  pkg_validate "$@"
  log "pkg"
  for name in "$@"; do
    if path=$(command -v "$(pkg_command "$name")"); then
      printf '  %-16s %-10s %s\n' "$name" installed "$path"
    else
      printf '  %-16s missing\n' "$name"
    fi
  done
}
