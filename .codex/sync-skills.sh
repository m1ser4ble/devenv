#!/bin/sh
# Run from the devenv checkout. Never publish unrelated files or local commits.
set -eu
export GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=15'
git_root=$(git rev-parse --show-toplevel)
cd "$git_root"
[ "$(git symbolic-ref -q HEAD)" = refs/heads/master ] || exit 0
[ "$(git remote get-url --push origin)" = "$1" ] || exit 1
[ "$(git remote get-url origin)" = "$1" ] || exit 1
for state in MERGE_HEAD REVERT_HEAD CHERRY_PICK_HEAD rebase-apply rebase-merge sequencer; do
    [ ! -e "$(git rev-parse --git-path "$state")" ] || exit 0
done
git diff --cached --quiet || exit 0

git fetch -q origin master
remote=$(git rev-parse origin/master)
head=$(git rev-parse HEAD)
pending=refs/devenv/skills-pending
if [ "$head" != "$remote" ]; then
    if git merge-base --is-ancestor "$head" "$remote"; then
        git merge --ff-only --no-autostash --no-overwrite-ignore -q "$remote"
    elif [ "$head" = "$(git rev-parse -q --verify "$pending" || true)" ]; then
        git push -q origin "$head:refs/heads/master"
        git update-ref -d "$pending" "$head"
        exit 0
    else
        echo "Skill sync paused: local commits on master. Check git status." >&2
        exit 1
    fi
fi

# Public repository: only these existing files may be auto-committed.
set -- .codex/skills/research-and-explain/SKILL.md \
       .codex/skills/research-and-explain/agents/openai.yaml \
       .codex/skills/tensor-ops/SKILL.md \
       .codex/skills/tensor-ops/agents/openai.yaml \
       .codex/skills/tensor-ops/references/3-Figure2-1.png \
       .codex/skills/tensor-ops/references/5-Figure3-1.png
for file do
    [ -f "$file" ] && [ -s "$file" ] && [ ! -L "$file" ] || exit 1
done
git ls-files --error-unmatch -- "$@" >/dev/null
git diff --quiet HEAD -- "$@" && exit 0
[ "$(git symbolic-ref -q HEAD)" = refs/heads/master ] && [ "$(git rev-parse HEAD)" = "$remote" ] || exit 1
git commit --quiet --only -m 'Sync Codex skill updates' -- "$@"
commit=$(git rev-parse HEAD)
[ "$(git rev-parse "$commit^")" = "$remote" ] || exit 1
git update-ref "$pending" "$commit"
git push -q origin "$commit:refs/heads/master"
git update-ref -d "$pending" "$commit"
