#!/bin/bash


function rmnstd() {
	if [ -d ~/.nstd ]; then
		rm -rf ~/.nstd
	fi
}
alias delnstd='rmnstd'



