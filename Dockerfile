FROM debian:trixie-slim

# Docker file to check out the environment files 
# and install the tools we need to build


# install some basic tools
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    curl \
    git \
    make \
    unzip \
    gcc \
    procps \
    bash \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /root/.config/

# install python
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    libffi-dev \
    libssl-dev \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# install nodejs (22 = current LTS)
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
RUN apt-get install -y nodejs
RUN node --version
RUN npm --version

# install google gemini
RUN npm install -g @google/gemini-cli

# let's install tmux and fish
RUN apt-get install -y tmux fish kubectl kitty

# neovim from the official release: apt's 0.10 is too old for config/nvim (needs 0.12+)
ARG NVIM_VERSION=v0.13.0
COPY env/install-nvim.sh /tmp/install-nvim.sh
RUN /tmp/install-nvim.sh "${NVIM_VERSION}" && rm /tmp/install-nvim.sh

# tree-sitter CLI: nvim-treesitter compiles its parsers with it
ARG TREE_SITTER_VERSION=v0.27.3
COPY env/install-tree-sitter.sh /tmp/install-tree-sitter.sh
RUN /tmp/install-tree-sitter.sh "${TREE_SITTER_VERSION}" && rm /tmp/install-tree-sitter.sh


# install golang
RUN apt-get install -y golang
# install rust
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
ENV PATH="/root/.cargo/bin:${PATH}"
RUN rustc --version
RUN cargo --version

RUN mkdir -p /dottest
COPY . /dottest
WORKDIR /dottest
RUN ./dots install base
RUN cat ~/.bash_profile >> ~/.bashrc

# test: the installed nvim config must start cleanly.
# First run installs the plugins and waits for every treesitter parser to compile
# (quitting mid-compile leaves stale tree-sitter locks); it fails if any is missing.
# The second run must print no errors.
RUN nvim --headless "+Lazy! sync" -c 'luafile tests/nvim-parsers.lua'
RUN out="$(nvim --headless +qa 2>&1)"; echo "$out"; \
    if echo "$out" | grep -qE 'Error|E[0-9]+:|requires'; then \
      echo "FAIL: nvim reported errors on startup" >&2; exit 1; \
    fi; \
    echo "PASS: nvim $(nvim --version | head -1) starts cleanly"

# Run the application.
CMD ["tail", "-f", "/dev/null"]
