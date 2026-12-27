#!/bin/bash
#
# Install the tree-sitter CLI on Linux from the official release binary.
# nvim-treesitter needs it (0.26.1+) to compile parsers; distro packages are too
# old and nvim-treesitter advises against the npm one.
#
# Usage: install-tree-sitter.sh [version]    (default: TREE_SITTER_VERSION or v0.27.3)
# Installs to /usr/local/bin/tree-sitter. Uses sudo when not running as root.

set -euo pipefail

VERSION="${1:-${TREE_SITTER_VERSION:-v0.27.3}}"

case "$(uname -m)" in
  x86_64 | amd64) ARCH=x64 ;;
  aarch64 | arm64) ARCH=arm64 ;;
  *) echo "install-tree-sitter: unsupported architecture $(uname -m)" >&2; exit 1 ;;
esac

if [ "$(uname -s)" != "Linux" ]; then
  echo "install-tree-sitter: Linux only (use 'brew install tree-sitter-cli' on macOS)" >&2
  exit 1
fi

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
fi

URL="https://github.com/tree-sitter/tree-sitter/releases/download/${VERSION}/tree-sitter-linux-${ARCH}.gz"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "install-tree-sitter: downloading ${URL}"
curl -fsSL "$URL" -o "$TMP/tree-sitter.gz"
gunzip "$TMP/tree-sitter.gz"
chmod +x "$TMP/tree-sitter"
if ! "$TMP/tree-sitter" --version >/dev/null 2>&1; then
  echo "install-tree-sitter: the release binary does not run here; it needs glibc 2.39+" >&2
  echo "(Ubuntu 24.04, Debian 13). On older systems build it with Rust instead:" >&2
  echo "  cargo install tree-sitter-cli --locked --version ${VERSION#v}" >&2
  exit 1
fi
$SUDO mkdir -p /usr/local/bin
$SUDO install -m 755 "$TMP/tree-sitter" /usr/local/bin/tree-sitter

/usr/local/bin/tree-sitter --version
