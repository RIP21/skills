#!/usr/bin/env sh
# Merge new commits from upstream (t3dotgg/tstack) into this repo and relink.
# Your edits to upstream skills survive: git merges them line by line and stops
# on a real conflict.
set -eu

cd "$(dirname "$0")"
URL=https://github.com/t3dotgg/tstack.git

if [ -n "$(git status --porcelain)" ]; then
	echo "Commit or stash your changes first." >&2
	exit 1
fi

git remote get-url upstream >/dev/null 2>&1 || git remote add --no-tags upstream "$URL"
git fetch --quiet upstream

if git merge-base --is-ancestor upstream/main HEAD; then
	echo "Already up to date with upstream."
else
	git log --oneline HEAD..upstream/main
	# .gitattributes keeps our README and LICENSE through this driver.
	if ! git -c merge.ours.driver=true merge --no-edit upstream/main; then
		echo "Resolve the conflicts, run 'git commit', then ./install.sh" >&2
		exit 1
	fi
	echo "Review with: git diff ORIG_HEAD HEAD   Undo with: git reset --hard ORIG_HEAD"
fi

./install.sh
