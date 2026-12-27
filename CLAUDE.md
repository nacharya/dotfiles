# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal dotfiles repository managing development environment configurations for macOS, Linux (Ubuntu 24.04+/Debian 12+), and WSLv2. The primary tool is the `dots` script which installs/manages configs.

## Common Commands

### Installation
```bash
./dots install pkg [name...]     # Install system packages (homebrew on macOS, apt on Linux; default: all)
./dots remove pkg <name...>|--all  # --all keeps git and curl
./dots install base    # Copy configs to ~/.config/ (nvim, tmux, kitty, ranger, xenv)
./dots remove base     # Saves to ~/.xbackup/<date>-pre-remove first
./dots install cloud [aws|azure|gcloud]  # Copy cloud configs to ~/.aws, ~/.azure, ~/.config/gcloud (never overwrites)
./dots remove cloud [aws|azure|gcloud]   # Saves to ~/.xbackup/<date>-pre-remove first
./dots show [base|cloud|pkg|<config>]    # Display current configuration status
./dots backup [base|cloud|all|list]   # Dated backup to ~/.xbackup/YYYYMMDD-HHMMSS/ (default: base)
./dots restore [latest|<date>]        # Replace paths from a backup; snapshots current to <date>-pre-restore first
```

### Testing
```bash
make test         # shellcheck + bats tests for ./dots (temporary $HOME, fake brew/apt)
make              # Build Docker image (dotenv:latest)
make run          # Run container with dotfiles mounted at /data
make shell        # Open shell in running container
make stop         # Stop running container
make logs         # View container logs
make clean        # Remove the test container and image
```

### Linting
```bash
make ruff         # Run Python linting (ruff check)
make ruff-fix     # Auto-fix Python issues
```

## Architecture

### Core Structure
- `dots` — Entry point: usage, argument parsing and dispatch. Must run on bash 3.2 (macOS). Exit codes: 0 ok, 1 failed, 2 bad usage
- `lib/` — The work behind `dots`: `common.sh` (helpers), `base.sh`, `cloud.sh` (provider table), `pkg.sh` (package list, brew/apt), `backup.sh`
- `tests/dots.bats` — Behaviour tests for `dots`
- `config/` — Tool-specific configuration directories, each installed to `~/.config/<tool>/`
- `env/` — Shell profile files (`gitconfig`, `bash_profile`)
- `cloud/` — Cloud provider configs (AWS, Azure, GCP), installed to `~/.<provider>/`
- `Dockerfile` — Debian Trixie Slim image that validates installation via `./dots install base`

### Shell Initialization Chain
`~/.bash_profile` → `~/.config/xenv/xbashrc` → individual env scripts (goenv.sh, pyenv.sh, rustenv.sh, gitenv.sh, genai.sh, aliases)

### Neovim Setup (`config/nvim/`)
Lua-based config using `lazy.nvim` (targets Neovim 0.12+). Key plugin categories:
- LSP: `nvim-lspconfig` via the native `vim.lsp.config`/`vim.lsp.enable` API; completion with coq_nvim; formatting with conform.nvim
- Treesitter: nvim-treesitter `main` branch (parser installer only; needs `tree-sitter` CLI) + built-in `vim.treesitter` highlighting, nvim-treesitter-textobjects
- AI: CodeCompanion (Gemini / LM Studio), claudecode.nvim (Claude Code IDE integration, `<leader>c…`)
- Navigation: Telescope, Oil
- UI: solarized-osaka theme, alpha (startup), lualine, bufferline, noice, gitsigns

Language servers are external binaries (brew/rustup), not managed by Mason: lua-language-server, bash-language-server, python-lsp-server + ruff, tinymist, typescript 7 (`tsc --lsp`), gopls, rust-analyzer (`rustup component add rust-analyzer rust-src`).

### Tmux (`config/tmux/tmux.conf`)
- Prefix: `Ctrl-A`
- Splits: `|` (horizontal), `-` (vertical)
- Pane navigation: `hjkl` or `Alt+arrows`
- Plugins managed via tpm: tmux-sensible, vim-tmux-navigator, catppuccin, tmux-resurrect

### Environment Files (`config/xenv/`)
- `env.sh` — API key placeholders (OpenAI, HuggingFace, Gemini, Azure, Anthropic)
- `genai.sh` — AI tools (Gemini CLI, etc.) setup
- `aliases` — Defines `vim→nvim`, tmux shortcuts, ranger

### Testing Strategy
`make test` covers the `dots` script. The Dockerfile serves as the integration test: it installs all system dependencies and runs `./dots install base` to verify configs can be installed cleanly. Run `make` + `make run` to test changes in an isolated environment.
