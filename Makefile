SHELL := /bin/bash
PROFILE ?= xubuntu-26.04-desktop
FORMATO := ./bin/formato

.PHONY: check test site plan apply verify doctor clean

check: site test

test:
	bash tests/run.sh

site:
	bash tools/build-site.sh

plan:
	$(FORMATO) plan --profile $(PROFILE)

apply:
	$(FORMATO) apply --profile $(PROFILE)

verify:
	$(FORMATO) verify --profile $(PROFILE)

doctor:
	$(FORMATO) doctor

clean:
	rm -rf site/.tmp
