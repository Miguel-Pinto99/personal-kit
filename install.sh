#!/usr/bin/env bash
# Links every skill in this repo into ~/.claude/skills (Mac and Linux).
set -euo pipefail

# On Windows, ln -s copies the folder instead of linking it.
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) echo "On Windows, run install.ps1 instead." >&2; exit 1 ;;
esac

target="${1:-$HOME/.claude/skills}"
source_dir="$(cd "$(dirname "$0")" && pwd)/skills"
# Backups stay outside the skills folder, or Claude would load them as skills.
backup="$(dirname "$target")/skills-backup-$(date +%Y%m%d-%H%M%S)"

mkdir -p "$target"

for skill in "$source_dir"/*/; do
  skill="${skill%/}"
  name="$(basename "$skill")"
  link="$target/$name"

  # Skip when the target folder is itself a link to the repo, so the skill is not moved away.
  if [ ! -L "$link" ] && [ "$link" -ef "$skill" ]; then
    echo "$name: already linked"
    continue
  fi

  if [ -L "$link" ]; then
    if [ "$(readlink "$link")" = "$skill" ]; then
      echo "$name: already linked"
      continue
    fi
    rm "$link"
  elif [ -e "$link" ]; then
    mkdir -p "$backup"
    mv "$link" "$backup/"
    echo "$name: old copy moved to $backup"
  fi

  ln -s "$skill" "$link"
  echo "$name: linked"
done
