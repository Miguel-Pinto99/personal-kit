#!/usr/bin/env bash
# Runs install.sh against a throwaway folder: first run, second run and an old copy in the way.
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
target="$work/claude/skills"

mkdir -p "$target/manage-jira-ticket-guideline"
echo old > "$target/manage-jira-ticket-guideline/old.txt"

"$root/install.sh" "$target"
"$root/install.sh" "$target" | tee "$work/second.log"

for skill in "$root"/skills/*/; do
  name="$(basename "$skill")"
  [ -L "$target/$name" ] && [ -f "$target/$name/SKILL.md" ]
  grep -qx "$name: already linked" "$work/second.log"
done
compgen -G "$work/claude/skills-backup-*/manage-jira-ticket-guideline/old.txt" > /dev/null

# A target that is a link to the repo folder keeps the skills where they are.
ln -s "$root/skills" "$work/linked"
"$root/install.sh" "$work/linked"
[ -f "$root/skills/manage-jira-ticket-guideline/SKILL.md" ] && [ ! -L "$root/skills/manage-jira-ticket-guideline" ]
echo "install.sh: passed"
