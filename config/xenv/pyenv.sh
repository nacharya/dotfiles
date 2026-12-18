#!/bin/bash


function rmnstd() {
	if [ -d ~/.nstd ]; then
		rm -rf ~/.nstd
	fi
}
alias delnstd='rmnstd'

# Rebuild ~/.nstd from scratch on Homebrew's python@3.14, from the package
# list in nstd-requirements.txt. Project-specific packages go in project venvs.
function rebuild_nstd() {
	local req="$HOME/.config/xenv/nstd-requirements.txt"
	[ -n "${VIRTUAL_ENV-}" ] && deactivate 2>/dev/null
	rmnstd
	uv venv --seed --python /opt/homebrew/opt/python@3.14/bin/python3.14 ~/.nstd &&
		VIRTUAL_ENV="$HOME/.nstd" uv pip install -r "$req" &&
		source ~/.nstd/bin/activate
}



