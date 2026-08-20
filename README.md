# skills

Agent skills I actually use, installed once and shared across every coding agent on the machine.

## Layout

One canonical copy lives in `~/.agents/skills/<name>/`, and each agent gets a symlink into it:

```
~/.agents/skills/babysit/      <- the real thing (a symlink to this repo after install)
~/.claude/skills/babysit       -> ../../.agents/skills/babysit
~/.gemini/skills/babysit       -> ../../.agents/skills/babysit
~/.cursor/skills/babysit       -> ../../.agents/skills/babysit
```

Editing the skill in this repo changes it for every agent at once, which is the whole point. Codex has no skill directory, so it gets a one-line pointer in `~/.codex/AGENTS.md` instead.

## Install

```sh
git clone git@github.com:RIP21/skills.git
cd skills && ./install.sh
```

The script symlinks every skill under `skills/` into `~/.agents/skills/`, links that into whichever agent homes already exist, and appends the Codex pointer if it is missing. Running it twice is harmless. If a skill name already exists as a real directory it gets moved aside to `<name>.bak` rather than clobbered.

Nothing is installed globally and nothing is copied, so `git pull` in this repo is the update mechanism.

## Skills

### babysit

Watch one PR until it merges. Each tick it reads three signals (conflicts with the target branch, the checks, the review comments), fixes what it can, pushes, and hands back only what genuinely needs you.

It fixes and pushes rather than just reporting. Red CI gets diagnosed from `--log-failed` and fixed, a branch that has fallen behind target gets the target merged in, conflicts go through a conflict-resolution pass, and mechanical review feedback gets applied and the thread resolved. Design disagreements, questions aimed at you, and anything it would have to invent an answer to get escalated instead.

Three details that matter more than they look:

**Pacing is condition-driven.** 270 second ticks while something is in flight (checks running, a push just landed, a thread still open), dropping to 1800 once the PR is quiet and only waiting on a human, and escalating back up when a reviewer shows up. 270 rather than 300 because 300 is the usual prompt cache TTL, so a five minute sleep pays a full cache miss and buys nothing.

**There is a ledger** at `.git/babysit-<pr>.json`. A long loop gets its context summarised, and without persisted state the agent re-argues threads it already closed and retries the same failing fix forever. `.git/` is untracked and per-checkout, so nothing leaks into the repo.

**Two attempts per failing check, then it stops guessing.** A third failure of the same check means it does not understand the problem, and a loop that guesses at CI fixes every few minutes is worse than one that stops and tells you.

Invoke it as `/babysit <pr>`. On Claude Code, wrap it in the loop skill (`/loop /babysit 123`) with no interval, which turns on dynamic pacing and lets the skill schedule its own wakeups; without that it falls back to a blocking sleep. Needs `git` and `gh`.

## Writing your own

Skills here are user-invoked (`disable-model-invocation: true`), so they cost zero context until you type their name. Frontmatter keys other agents do not recognise are ignored, so a skill written for Claude Code works elsewhere as long as the body does not assume Claude-only tools. Where a skill needs a host capability, branch on it and give the fallback, the way babysit does for sleeping and notifying.

## License

MIT
