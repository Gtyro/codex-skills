#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_DIR="${CODEX_HOME:-$HOME/.codex}/skills"

force=0
export_all=0
skills=()

usage() {
  cat <<'EOF'
Usage:
  export_from_codex_home.sh --all [--force]
  export_from_codex_home.sh <skill-name> [<skill-name> ...] [--force]

Options:
  --all      Export skills already managed by this repository.
  --force    Overwrite existing skill directories in this repository.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      export_all=1
      ;;
    --force)
      force=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [[ ! "$1" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
        echo "Invalid skill name: $1" >&2
        exit 1
      fi
      skills+=("$1")
      ;;
  esac
  shift
done

if [[ $export_all -eq 1 ]]; then
  mapfile -t skills < <("$ROOT_DIR/scripts/list_skills.sh")
fi

if [[ ${#skills[@]} -eq 0 ]]; then
  usage
  exit 1
fi

for skill_name in "${skills[@]}"; do
  src_dir="$SOURCE_DIR/$skill_name"
  dst_dir="$ROOT_DIR/skills/$skill_name"

  if [[ -L "$src_dir" || ! -f "$src_dir/SKILL.md" ]]; then
    echo "Skip ${skill_name}: no regular installed skill at ${src_dir}"
    continue
  fi

  if [[ -e "$dst_dir" || -L "$dst_dir" ]]; then
    if [[ $force -ne 1 ]]; then
      echo "Skip ${skill_name}: already exists at ${dst_dir} (use --force to overwrite)"
      continue
    fi
    rm -rf "$dst_dir"
  fi

  mkdir -p "$dst_dir"
  rsync -a "$src_dir/" "$dst_dir/"
  echo "Exported ${skill_name} -> ${dst_dir}"
done
