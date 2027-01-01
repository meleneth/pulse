.PHONY: build check lint test test-vm example verify

export PULSE_UID := $(shell id -u)
export PULSE_GID := $(shell id -g)

build:
	docker compose build blood

check:
	./bin/blood --frozen check

lint:
	./bin/blood --frozen lint

test:
	./bin/blood --frozen test --engine native

test-vm:
	./bin/blood --frozen test --engine vm

example:
	./bin/blood --frozen run fleet.main

verify:
	docker compose run --rm --entrypoint /bin/bash blood ./bin/verify
