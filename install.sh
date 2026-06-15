#!/usr/bin/env sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
target_dir="${HOME}/.agents/skills"
timestamp=$(date +%Y%m%d%H%M%S)

mkdir -p "$target_dir"

for skill_path in "$repo_dir"/skills/*; do
  [ -d "$skill_path" ] || continue

  skill_name=$(basename "$skill_path")
  target_path="$target_dir/$skill_name"

  if [ -L "$target_path" ]; then
    current_target=$(readlink "$target_path")
    if [ "$current_target" = "$skill_path" ]; then
      printf '%s already linked\n' "$skill_name"
      continue
    fi
    mv "$target_path" "$target_path.bak-$timestamp"
  elif [ -e "$target_path" ]; then
    mv "$target_path" "$target_path.bak-$timestamp"
  fi

  ln -s "$skill_path" "$target_path"
  printf '%s linked\n' "$skill_name"
done

