# skills

Agent skills I actually use, installed once and shared across every coding agent on the machine.

Most of them come from [t3dotgg/tstack](https://github.com/t3dotgg/tstack). They are edited here in place and still take updates from there.

## Layout

One canonical link per skill lives in `~/.agents/skills/`, and each agent links to that:

```
~/.agents/skills/council            -> this repo, skills/council
~/.claude/skills/council            -> ../../.agents/skills/council
~/.config/opencode/skills/council   -> ../../../.agents/skills/council
```

Cursor, Gemini, Copilot and Pi work the same way when their folder exists. Codex reads `~/.agents/skills` itself. Nothing is copied, so an edit in this repo reaches every agent at once.

## Install

```sh
git clone git@github.com:RIP21/skills.git
cd skills && ./install.sh
```

Rerun `./install.sh` after you add, rename, or delete a skill. It never replaces a skill it did not link: it reports the name and exits 1.

## Update from upstream

```sh
./update.sh
git push
```

It merges new tstack commits and links any new skills. Edits made here are kept (list them with `git diff upstream/main -- skills`). If upstream changed the same lines, git stops on the conflict for you to resolve.

Always merge upstream, never squash it: git needs the shared history to tell your edits from theirs.

## Skills

| Skill | Say | What it does |
|---|---|---|
| `full-send` | "full send" | Takes a change to a merged PR with nobody watching. |
| `full-stop` | "full stop" | Same, but stops when the PR is ready for you to merge. |
| `council` | "council" | Review by three models from different providers, until they agree. |
| `sol-loop` | "sol loop" | Review by GPT Sol in a loop. |
| `file-pr` | "file a PR" | Files a short PR that leads with the problem. |
| `takeover` | "take over" | Finishes someone else's PR, branch, or thread, and keeps their credit. |
| `babysit-pr` | "babysit" | Watches a PR through CI and review bots, and fixes real findings. |
| `modernize` | "modernize" | Rebases an old PR and decides if it should still exist. |
| `catch-up` | "catch up" | Gets you back into an old thread, or drops it if the work is obsolete. |
| `leaving-pr-comments` | (automatic) | Formats comments an agent posts for you. |

## Writing your own

Add `skills/<name>/SKILL.md` and run `./install.sh`. Set `disable-model-invocation: true` for a skill that should only run when you type its name; it then costs zero context. Frontmatter keys other agents do not recognise are ignored, so a skill written for Claude Code works elsewhere as long as the body does not assume Claude-only tools. Where a skill needs a host capability, branch on it and give the fallback, the way `babysit-pr` does for waiting.

## License

MIT. The tstack skills are by Theo Browne, also MIT.
