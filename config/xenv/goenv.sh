#!/bin/bash


# create a GO environment
#export GOROOT=/usr/local/opt/go/libexec
export GOPATH=$HOME/go # don't forget to change your path correctly!
export PATH=$PATH:$GOPATH/bin
export GOBIN=$GOPATH/bin


# Go related
if [ ! -d $GOPATH ]; then 
	mkdir -p $GOPATH $GOPATH/src $GOPATH/pkg $GOPATH/bin
fi

deps()
{
	go list -f '{{ join .Deps  "\n"}}' . | grep $1
}

imports()
{
	go list -f '{{ join .Imports "\n" }}' $1
}



