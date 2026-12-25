#!/bin/sh
# Exercise both directions without using the user's Codex home or GitHub.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export CODEX_HOME="$tmp/codex"
export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.org
export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.org
origin="$tmp/origin.git"
git init -q --bare -b master "$origin"
git init -q -b master "$tmp/local"
cp -R .codex "$tmp/local/"
cd "$tmp/local"
git remote add origin "$origin"
git add .codex
git commit -qm initial
git push -qu origin master
git clone -q "$origin" "$tmp/other"

sh .codex/install-skills.sh
echo local >> "$CODEX_HOME/skills/tensor-ops/SKILL.md"
echo private > .codex/skills/tensor-ops/private.txt
sh .codex/sync-skills.sh "$origin"
git -C "$tmp/other" pull -q --ff-only
grep -qx local "$tmp/other/.codex/skills/tensor-ops/SKILL.md"
test ! -e "$tmp/other/.codex/skills/tensor-ops/private.txt"

echo remote >> "$tmp/other/.codex/skills/research-and-explain/SKILL.md"
git -C "$tmp/other" commit -qam upstream
git -C "$tmp/other" push -q
sh .codex/sync-skills.sh "$origin"
grep -qx remote "$CODEX_HOME/skills/research-and-explain/SKILL.md"
