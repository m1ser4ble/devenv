#!/bin/sh
# Link just the two managed skills. Back up matching local copies before linking.
set -eu
cd "$(dirname "$0")/.."
root=$(pwd -P)
home=${CODEX_HOME:-$HOME/.codex}
skills="$home/skills"
mkdir -p "$skills"
for name in research-and-explain tensor-ops; do
    src="$root/.codex/skills/$name"
    dest="$skills/$name"
    test -f "$src/SKILL.md"
    [ "$src" -ef "$dest" ] && continue
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        if [ -L "$dest" ] || ! diff -qr "$src" "$dest"; then
            echo "Not replacing a different skill: $dest" >&2
            exit 1
        fi
        mkdir -p "$home/backups"
        backup=$(mktemp -d "$home/backups/$name.XXXXXX")
        mv "$dest" "$backup/$name"
        echo "Backup: $backup/$name"
    fi
    ln -s "$src" "$dest"
done

[ "${1:-}" = --auto ] || exit 0
label=com.m1ser4ble.devenv.skills
agent="$HOME/Library/LaunchAgents/$label.plist"
support="$HOME/Library/Application Support/$label"
mkdir -p "$(dirname "$agent")" "$support" "$HOME/Library/Logs"
# A remote update cannot silently change the program run by launchd.
install -m 700 .codex/sync-skills.sh "$support/sync.sh"
python3 - "$agent" "$label" "$root" "$support" "$(git remote get-url origin)" <<'PY'
from pathlib import Path
import plistlib, sys
agent, label, root, support, origin = sys.argv[1:]
config = dict(Label=label, WorkingDirectory=root, RunAtLoad=True, StartInterval=300,
              ProgramArguments=["/bin/sh", support + "/sync.sh", origin],
              StandardErrorPath=str(Path.home() / "Library/Logs" / (label + ".log")))
Path(agent).write_bytes(plistlib.dumps(config))
PY
domain="gui/$(id -u)"
launchctl bootout "$domain/$label" 2>/dev/null || true
launchctl bootstrap "$domain" "$agent"
