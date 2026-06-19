#!/usr/bin/env sh
set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
timestamp=$(date +%Y%m%d%H%M%S)

link_skills() {
  target_dir=$1
  backup_dir="${target_dir}_${timestamp}_bak"

  mkdir -p "$target_dir"

  for skill_path in "$repo_dir"/skills/*; do
    [ -d "$skill_path" ] || continue

    skill_name=$(basename "$skill_path")
    target_path="$target_dir/$skill_name"

    if [ -L "$target_path" ]; then
      current_target=$(readlink "$target_path")
      if [ "$current_target" = "$skill_path" ]; then
        printf '%s/%s already linked\n' "$target_dir" "$skill_name"
        continue
      fi
      mkdir -p "$backup_dir"
      mv "$target_path" "$backup_dir/$skill_name"
    elif [ -e "$target_path" ]; then
      mkdir -p "$backup_dir"
      mv "$target_path" "$backup_dir/$skill_name"
    fi

    ln -s "$skill_path" "$target_path"
    printf '%s/%s linked\n' "$target_dir" "$skill_name"
  done
}

link_skills "${HOME}/.agents/skills"
link_skills "${HOME}/.claude/skills"
