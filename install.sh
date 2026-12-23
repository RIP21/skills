#!/usr/bin/env sh
# Link every skill in this repo into ~/.agents/skills, then into each agent home.
# Safe to rerun: it adds links for new skills, removes links for deleted ones, and
# never replaces a folder or link it did not make.
set -eu

REPO=$(cd "$(dirname "$0")" && pwd -P)
CANON="$HOME/.agents/skills"
# Codex is missing on purpose: it reads ~/.agents/skills itself.
AGENTS=".claude .cursor .gemini .copilot .config/opencode .pi/agent"

skipped=0

# link <target> <link>
link() {
	if [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]; then
		return
	fi
	if [ -e "$2" ] || [ -L "$2" ]; then
		echo "SKIPPED $2: already exists and is not ours" >&2
		skipped=1
		return
	fi
	ln -s "$1" "$2"
	echo "linked $2"
}

# unlink_ours <target> <link>
unlink_ours() {
	if [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]; then
		rm "$2"
		echo "removed $2"
	fi
}

# .config/opencode -> ../../../.agents/skills
canon_from() {
	printf '%s/.agents/skills' "$(printf '%s/skills' "$1" | sed 's|[^/][^/]*|..|g')"
}

enabled() {
	[ -f "$REPO/skills/$1/SKILL.md" ] && ! grep -qx "$1" "$REPO/unlinked.txt" 2>/dev/null
}

mkdir -p "$CANON"

for src in "$REPO"/skills/*/; do
	name=$(basename "$src")
	enabled "$name" || continue
	link "$REPO/skills/$name" "$CANON/$name"
	# If the name is taken by another skill, do not spread that one around.
	[ "$(readlink "$CANON/$name" || true)" = "$REPO/skills/$name" ] || continue
	for agent in $AGENTS; do
		[ -d "$HOME/$agent" ] || continue
		mkdir -p "$HOME/$agent/skills"
		link "$(canon_from "$agent")/$name" "$HOME/$agent/skills/$name"
	done
done

# Drop links to skills that were deleted, renamed, or listed in unlinked.txt.
for canon in "$CANON"/*; do
	[ -L "$canon" ] || continue
	name=$(basename "$canon")
	[ "$(readlink "$canon")" = "$REPO/skills/$name" ] || continue
	enabled "$name" && continue
	for agent in $AGENTS; do
		unlink_ours "$(canon_from "$agent")/$name" "$HOME/$agent/skills/$name"
	done
	unlink_ours "$REPO/skills/$name" "$canon"
done

[ "$skipped" = 0 ] || exit 1
echo "all skills linked"
