---
name: babysit
description: "Watch one PR until it merges, fixing conflicts, red checks and review feedback as they appear."
disable-model-invocation: true
---

# Babysit

Keep one PR moving until it merges. Each tick you read three signals (conflicts with the target branch, the checks, the review comments), fix what you can, push, hand back what needs the human, then sleep.

Work out how this host sleeps (step 5) before the first tick, because a host with no timer changes what you can honestly promise the user. Everything else here is the same on every host and needs only `git` and `gh`.

## 1. Load the ledger

`.git/babysit-<number>.json` carries what you learned on earlier ticks. Create it on the first tick:

```json
{
  "pr": 123,
  "handled": ["review comment ids you already fixed or answered"],
  "attempts": { "check-name": 1 },
  "lastHead": "head sha you saw last tick",
  "escalated": ["what you handed back to the user, and when"]
}
```

Read it before anything else. Without it you re-argue settled threads and retry the same failing fix forever.

## 2. Read the three signals

```bash
gh pr view <pr> --json number,state,isDraft,headRefName,baseRefName,headRefOid,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup
gh pr checks <pr>
```

If state is `MERGED` or `CLOSED`, report and end the loop (step 5).

Two gotchas the CLI does not confess:

- `mergeable` is computed lazily, so the first read after any push returns `UNKNOWN`. Re-poll after ~15s. `UNKNOWN` is not clean.
- REST review comments carry no resolution state, so `--json comments` makes you re-read threads someone already closed. Get threads with resolution from GraphQL instead:

```bash
gh api graphql -f query='{repository(owner:"O",name:"R"){pullRequest(number:N){
  reviewThreads(first:100){nodes{isResolved isOutdated path
    comments(first:20){nodes{databaseId author{login} body}}}}}}}'
```

Skip threads that are resolved, outdated, or already in `handled`. Everything left is your work list.

## 3. Fix what you can

Fetch before you touch the branch, and push only commits you authored on top of what is already there. Force-pushing over someone else's work is off the table.

**Stale or conflicting with target.** `mergeStateStatus` of `BEHIND` means merge the target branch in. `CONFLICTING` means work through the `resolving-merge-conflicts` skill. Match the branch's own history: merge if it already has merge commits, rebase only where the repo keeps history linear.

**Red checks.** Pull the failure with `gh run view <run-id> --log-failed`, fix the cause, push. Cap it at two attempts per check name, tracked in `attempts`. A third failure of the same check is a signal you are guessing, so escalate it instead.

**Review comments.** A human outranks a bot. Where they disagree, do what the human said and say so on the thread. Apply anything mechanical (naming, dead code, a missed edge case, a lint the bot spotted). Escalate anything that changes the design, questions the approach, or asks you something you would be inventing an answer to. Reply on each thread with what you changed, mark it resolved, and add its id to `handled`.

## 4. Report

One short status: what moved this tick, what is red, what is waiting on the user. When you escalate, push a notification as well, since the point of a 30 minute loop is that nobody is watching the terminal. Claude Code has `PushNotification`; on macOS otherwise, `osascript -e 'display notification "..." with title "babysit"'`.

## 5. Sleep

Write the ledger, then sleep for:

- **In flight**, 270s. Checks are queued or running, you pushed this tick, or an unresolved thread is still open.
- **Quiet**, 1800s. Green, no conflicts, nothing unhandled, waiting on a human reviewer.
- **Merged or closed**, stop.

270 rather than 300 because 300 is the usual prompt cache TTL, so a five minute sleep pays a full cache miss and buys nothing.

Take the best sleep this host offers:

1. **A native timer**, which is the one that drops your context between ticks. In Claude Code that is `ScheduleWakeup`, available when the user invoked you as `/loop /babysit <pr>`; pass that same input back as `prompt`, and set `noop: true` on a tick where nothing moved so quiet holds collapse in the terminal.
2. **A blocking shell sleep**, `sleep 270`, which is what Codex, Gemini and Cursor give you. Mind the tool timeout: Claude Code caps a foreground Bash call at 600s and blocks bare `sleep` outright, so 1800s means chunking or the native timer.
3. **Neither**, in which case run one tick, report, and tell the user this was a single pass plus the interval to come back at.
