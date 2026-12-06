.PHONY: install lint format typecheck test check build all

UV ?= uv

install:
	$(UV) sync --locked --extra dev

lint:
	$(UV) run --no-sync ruff check .
	$(UV) run --no-sync ruff format --check .

format:
	$(UV) run --no-sync ruff format .
	$(UV) run --no-sync ruff check --fix .

typecheck:
	$(UV) run --no-sync mypy

test:
	$(UV) run --no-sync python -m pytest --cov=omniagi --cov-report=term-missing

check:
	$(UV) run --no-sync omniagi check
	$(UV) run --no-sync omniagi docs --check

build:
	$(UV) build

all: lint typecheck test check build
