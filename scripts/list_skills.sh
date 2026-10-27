#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_DIR="$ROOT_DIR/skills"

find "$SKILLS_DIR" -mindepth 1 -maxdepth 1 -type d \
  -print0 \
  | xargs -0 -I{} bash -c 'if [[ -f "{}/SKILL.md" ]]; then basename "{}"; fi' \
  | sort
