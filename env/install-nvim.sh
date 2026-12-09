#!/bin/bash
#
# Install Neovim on Linux from the official release tarball.
# Distro packages are too old for config/nvim (needs 0.12+): Debian 13 ships
# 0.10, Ubuntu 24.04 ships 0.9.
#
# Usage: install-nvim.sh [version]    (default: NVIM_VERSION or v0.12.6)
# Installs to /opt/nvim-linux-<arch> and links /usr/local/bin/nvim.
# Uses sudo when not running as root.

set -euo pipefail

VERSION="${1:-${NVIM_VERSION:-v0.12.6}}"

case "$(uname -m)" in
  x86_64 | amd64) ARCH=x86_64 ;;
  aarch64 | arm64) ARCH=arm64 ;;
  *) echo "install-nvim: unsupported architecture $(uname -m)" >&2; exit 1 ;;
esac

if [ "$(uname -s)" != "Linux" ]; then
  echo "install-nvim: Linux only (use 'brew install neovim' on macOS)" >&2
  exit 1
fi

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
fi

NAME="nvim-linux-${ARCH}"
URL="https://github.com/neovim/neovim/releases/download/${VERSION}/${NAME}.tar.gz"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "install-nvim: downloading ${URL}"
curl -fsSL "$URL" -o "$TMP/${NAME}.tar.gz"
tar -xzf "$TMP/${NAME}.tar.gz" -C "$TMP"

$SUDO rm -rf "/opt/${NAME}"
$SUDO mv "$TMP/${NAME}" "/opt/${NAME}"
$SUDO mkdir -p /usr/local/bin
$SUDO ln -sf "/opt/${NAME}/bin/nvim" /usr/local/bin/nvim

/usr/local/bin/nvim --version | head -1
