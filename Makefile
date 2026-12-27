DOCKER=docker

DOTENV_IMAGE=dotenv
DOTENV_VERSION=latest
DOTENV_CTR=dotenv

DOTENV_HOME=$(shell pwd)
DATAVOL=`pwd`
SRCDIR=$(DOTENV_HOME)
DOTENV_PYTHON= `pwd`/src

all: $(DOTENV_IMAGE)

.PHONY: all

$(DOTENV_IMAGE):
	$(DOCKER) build -t $(DOTENV_IMAGE) -f Dockerfile .

run: $(DATAVOL)
	$(DOCKER) run --rm -tid -p 8800:8800 \
		-v $(DATAVOL):/data \
		--network host \
		--name $(DOTENV_CTR) $(DOTENV_IMAGE)

$(DATAVOL):
	mkdir -p $(DATAVOL)
	mkdir -p $(DATAVOL)/models


ruff:
	ruff check $(DOTENV_PYTHON) 
ruff-fix:
	ruff check --fix $(DOTENV_PYTHON) 

# Needs shellcheck and bats. Uses a temporary $HOME and fake package managers.
.PHONY: test
test:
	shellcheck -x dots lib/*.sh
	bats tests/dots.bats

stop:
	$(DOCKER) stop $(DOTENV_CTR)

shell:
	$(DOCKER) exec -ti $(DOTENV_CTR) /bin/bash

logs:
	$(DOCKER) logs $(DOTENV_CTR) -f

save:
	$(DOCKER) commit $(DOTENV_CTR) $(DOTENV_IMAGE)

rmi:
	$(DOCKER) rmi $(DOTENV_IMAGE):$(DOTENV_VERSION)

# Only removes Docker objects. Never delete $(DATAVOL): it is this repo.
clean:
	-$(DOCKER) rm -f $(DOTENV_CTR)
	-$(DOCKER) rmi -f $(DOTENV_IMAGE):$(DOTENV_VERSION)

# TODO: this needs to change for dockerhub
publish:
	@docker tag $(DOTENV_IMAGE):$(DOTENV_VERSION) ghcr.io/nacharya/$(DOTENV_IMAGE):$(DOTENV_VERSION)
	@docker push ghcr.io/looma/$(DOTENV_IMAGE):$(DOTENV_VERSION)

