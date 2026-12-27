# shellcheck shell=bash
#
# Shared helpers. Needs DOTS_DIR (repo root), set by ./dots.

log()  { printf '%s\n' "$*"; }
warn() { printf 'dots: %s\n' "$*" >&2; }

# The operation failed.
die() {
  warn "$*"
  exit 1
}

# The command line was wrong.
usage_error() {
  warn "$*"
  warn "run './dots --help' for usage"
  exit 2
}

is_help() { [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; }

# in_list <word> <item>...
in_list() {
  local word=$1 item
  shift
  for item in "$@"; do
    [ "$item" = "$word" ] && return 0
  done
  return 1
}

# True for anything at the path, including a dangling symlink.
path_exists() { [ -e "$1" ] || [ -L "$1" ]; }

# Prints macos or linux; fails on anything else.
os_name() {
  case "$(uname -s)" in
    Darwin) echo macos ;;
    Linux) echo linux ;;
    *) return 1 ;;
  esac
}

# Run a command as root, with sudo only when it is needed.
run_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    sudo "$@"
  fi
}
