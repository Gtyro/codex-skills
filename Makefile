SHELL := /bin/bash

SKILL ?=
FORCE ?= 0
export SKILL FORCE

.PHONY: help install export

help:
	@echo "Primary targets:"
	@echo "  make install [SKILL=name] [FORCE=1]  Copy repository skills to Codex home"
	@echo "  make export  [SKILL=name] [FORCE=1]  Copy installed skills to this repository"
	@echo "  make help                            Show this command summary"
	@echo "SKILL defaults to all skills managed here. Existing destinations need FORCE=1."

install:
	@args=(--all); \
	if [[ -n "$$SKILL" ]]; then args=("$$SKILL"); fi; \
	if [[ "$$FORCE" == 1 ]]; then args+=(--force); \
	elif [[ "$$FORCE" != 0 ]]; then echo "FORCE must be 0 or 1" >&2; exit 1; fi; \
	./scripts/install_to_codex_home.sh "$${args[@]}"

export:
	@args=(--all); \
	if [[ -n "$$SKILL" ]]; then args=("$$SKILL"); fi; \
	if [[ "$$FORCE" == 1 ]]; then args+=(--force); \
	elif [[ "$$FORCE" != 0 ]]; then echo "FORCE must be 0 or 1" >&2; exit 1; fi; \
	./scripts/export_from_codex_home.sh "$${args[@]}"
