#!/bin/bash
#
# Non-secret environment defaults.
# Secrets and API keys go in ~/.config/xenv/.env (not tracked in git).

export EDITOR="nvim"

# git and language versions
if command -v git &> /dev/null; then
  export GIT_VERS="$(git --version | awk '{print $3}')"
  if [ -f "$HOME/.config/xenv/gitenv.sh" ]; then
    source "$HOME/.config/xenv/gitenv.sh"
  fi
fi

if command -v go &>/dev/null; then
  export GO_VERS="go: $(go version)"
  if [ -f "$HOME/.config/xenv/goenv.sh" ]; then
    source "$HOME/.config/xenv/goenv.sh"
  fi
fi

if command -v python3 &>/dev/null; then
  # Activate project virtualenv if present
  if [ -d "$HOME/.nstd" ]; then
    source "$HOME/.nstd/bin/activate"
    export PY_VERS="$(python3 --version) [nstd env active]"
  else
    export PY_VERS="$(python3 --version)"
  fi
  if [ -f "$HOME/.config/xenv/pyenv.sh" ]; then
    source "$HOME/.config/xenv/pyenv.sh"
  fi
fi

if command -v node &>/dev/null; then
  export NODE_VERS="$(node --version)"
fi

if [ -d "$HOME/.cargo" ]; then
  export CARGO_HOME="$HOME/.cargo"
  if [ -d "$CARGO_HOME/bin" ]; then
    export PATH="$CARGO_HOME/bin:$PATH"
    if command -v rustc &>/dev/null; then
      export RUST_VERS="rust: $(rustc --version)"
      export CARGO_VERS="cargo: $(cargo --version)"
      if [ -f "$HOME/.config/xenv/rustenv.sh" ]; then
        source "$HOME/.config/xenv/rustenv.sh"
      fi
    fi
  fi
fi

if command -v protoc &>/dev/null; then
  PROTOC_VERS="protoc: $(protoc --version)"
fi

function showenv() {
  echo "EDITOR: $EDITOR"
  if [ -n "$GIT_VERS" ]; then
    echo "GIT_VERS: $GIT_VERS"
  fi
  if [ -n "$GO_VERS" ]; then
    echo "GO_VERS: $GO_VERS"
  fi
  if [ -n "$PY_VERS" ]; then
    echo "PY_VERS: $PY_VERS"
  fi
  if [ -n "$NODE_VERS" ]; then
    echo "NODE_VERS: $NODE_VERS"
  fi
  if [ -n "$RUST_VERS" ]; then
    echo "RUST_VERS: $RUST_VERS"
  fi
  if [ -n "$CARGO_VERS" ]; then
    echo "CARGO_VERS: $CARGO_VERS"
  fi
  if [ -n "$PROTOC_VERS" ]; then
    echo "PROTOC_VERS: $PROTOC_VERS"
  fi
}
