#!/usr/bin/env sh
# Link every skill in this repo into ~/.agents/skills, then into each agent home.
set -eu

REPO=$(cd "$(dirname "$0")" && pwd)
CANON="$HOME/.agents/skills"
AGENTS="claude gemini cursor"
CODEX_AGENTS="$HOME/.codex/AGENTS.md"

mkdir -p "$CANON"

for src in "$REPO"/skills/*; do
	[ -d "$src" ] || continue
	name=$(basename "$src")

	# Canonical copy: absolute link into this checkout, so `git pull` updates every agent.
	target="$CANON/$name"
	if [ -d "$target" ] && [ ! -L "$target" ]; then
		mv "$target" "$target.bak"
		echo "moved existing $target aside to $target.bak"
	fi
	ln -sfn "$src" "$target"
	echo "linked $target -> $src"

	# Per-agent links, relative because the depth is always the same.
	for agent in $AGENTS; do
		[ -d "$HOME/.$agent" ] || continue
		mkdir -p "$HOME/.$agent/skills"
		link="$HOME/.$agent/skills/$name"
		if [ -d "$link" ] && [ ! -L "$link" ]; then
			mv "$link" "$link.bak"
			echo "moved existing $link aside to $link.bak"
		fi
		ln -sfn "../../.agents/skills/$name" "$link"
		echo "linked $link"
	done
done

# Codex has no skill directory, so point it at the canonical one.
if [ -d "$HOME/.codex" ] && ! grep -q '<!-- skills -->' "$CODEX_AGENTS" 2>/dev/null; then
	{
		printf '\n<!-- skills -->\n'
		printf 'Skills live in `~/.agents/skills/<name>/SKILL.md`. When the user types `/<name>` or names one, read that file and follow it.\n'
		printf '<!-- skills -->\n'
	} >>"$CODEX_AGENTS"
	echo "added skills pointer to $CODEX_AGENTS"
fi

echo "done"
