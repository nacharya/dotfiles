# xenv

This is a simple collection of dot files and scripts for a simple personalized
development environment setup on Unix-like systems.

## Features

- Bash environment (`xbashrc`, sourced from `~/.bash_profile`) that detects
  macOS or Linux and sets up `PATH`, Homebrew and Docker via Colima
- Language environments loaded from `env.sh` (git, Go, Python, Node.js, Rust,
  protoc); run `showenv` to print the detected versions
- Git prompt helpers and aliases (`gitenv.sh`)
- Aliases (`aliases`) for Neovim, tmux sessions, TUI tools (lazydocker,
  superfile, btop, ranger), Colima/Kubernetes and the `~/.nstd` Python venv
- GenAI helpers (`genai.sh`) to test Gemini and Anthropic API keys
- Secrets and machine-specific settings kept out of git in `.env`

## Environment

Please refer to the `dotenv.example` file for the list of environment variables
used in this setup. Copy it to `.env` and modify the values as needed.

By default, the setup loads `~/.config/xenv/.env` (sourced from `xbashrc`).

## Programming Language Support

Following language environments are supported:

- Rust
- Python3
- Go
- Node.js
