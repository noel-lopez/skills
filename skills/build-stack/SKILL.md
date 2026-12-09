---
name: build-stack
description: "Turn a spec into a GitButler stack of PRs, one branch per ticket."
disable-model-invocation: true
---

# Build stack

Carry every ticket of a spec through a `build` subagent and a `review-loop` subagent to atomic commits on its own branch of one GitButler stack, then open the stack as PRs assigned to the user. You are the **sole writer**: subagents implement, review and plan; you run every `but` write, one at a time, always naming file or hunk IDs. Invoking this skill is the user's explicit authorization for this run's `but` writes. The official `but` skill owns command syntax and IDs.

Translate everything a subagent sends you for the user into the user's language, and everything the user says for a subagent into English, changing nothing else.

## 1. Preflight

`git status --porcelain --untracked-files=all` must list only **hook files**: files whose content contains `GITBUTLER_MANAGED_HOOK_V1`. Anything else stops the run.

Then run [`scripts/check-stale-stacks`](scripts/check-stale-stacks) from the repo root: any output stops the run, naming each stack it lists.

Then note the current branch as the **original branch**, run `but setup`, then `but pull`.

## 2. Stack

Fetch the spec, its open tickets, and each one's blockers. A blocker is **satisfied** once it is closed or has its atomic commits. A ticket with an open blocker outside the spec, or in a blocker cycle, stops (step 5) before any branch exists.

Order the remaining tickets topologically, ties broken by tracker order. Name each branch by the repo's documented convention, or `<ticket-number>-<kebab-case title>` when there is none. Create the first with `but branch new <branch>` and each next one with `but branch new <branch> -A <previous-branch>`.

Done when `but status` shows a single stack holding every branch in that order.

## 3. Schedule

A ticket is **ready** when every blocker is satisfied. Launch the pipeline of every ready ticket at once, with no concurrency cap. A ticket is **in flight** from its launch until its atomic commits, and **claims** every path in the `Files:` lists it reports.

An escalated **overlap** makes the ticket **wait on** the in-flight ticket whose `Files:` list claims that path, as one more blocker; while no `Files:` list claims the path yet, hold the escalation until one does. If its branch sits below the blocker's, `but move <branch> --above <blocker-branch>`. Once that blocker is satisfied, resume the same subagent with "Overlap resolved: build on top." and its pipeline continues.

An escalated **environment need** (an install, a build, the apps running) is yours to meet: do it, then resume the same subagent with "Environment ready."

An escalated **user question** is a product question outside the implementer's HITL questions, or an environment need only the user can meet (credentials, a login, access to a service). Pass it to the user the moment it arrives, naming its ticket. The ticket waits on the user as one more blocker until the user replies, and step 3 stays open while it waits. Then resume the same subagent with "Reply: <the user's reply>."

Done when every ticket has its atomic commits or is stopped.

## 4. Ticket pipeline

**Matching** a `Files:` list: every listed path shows in `but diff`, and no other ticket in flight claims it. A failed match stops the ticket. [`scripts/cli-ids`](scripts/cli-ids) `<path>...` prints the file IDs of matched paths. Pass them as `$(scripts/cli-ids <path>...)` inside the `but` command itself, since zsh keeps an unquoted variable as one word.

### 4.1 Build

Launch a subagent with [`briefs/build.md`](briefs/build.md).

### 4.2 WIP commit

Match the `Files:` list, then `but commit -b <branch> -m "wip(#<ticket-number>)" <file-ids>`, and keep the change ID it prints.

Done when no listed path remains in `but diff`.

### 4.3 Review loop

Launch a fresh subagent, the implementer, with the loop message of [`briefs/implementer.md`](briefs/implementer.md). When it ends its turn with HITL questions, resume it with the HITL message. Once it sends its final report, match its `Files:` list, an empty list included, and `but amend -t <wip-change-id> <file-ids>` when there are changes.

Done when no listed path remains in `but diff`.

### 4.4 Prune comments

Resume the implementer with the prune message of [`briefs/implementer.md`](briefs/implementer.md). Match its `Files:` list, an empty list included, and `but amend -t <wip-change-id> <file-ids>` when there are changes.

Done when no listed path remains in `but diff`.

### 4.5 Commit plan

Resume the implementer with the plan message of [`briefs/implementer.md`](briefs/implementer.md).

Done when every change in `but diff <branch>` belongs to exactly one planned commit.

### 4.6 Replace the WIP

`but uncommit <wip-change-id>`, then one `but commit -b <branch> -m "<message>" <ids>` per planned commit, in plan order, naming file IDs, or for a file the plan splits across commits, the hunk IDs `but diff` prints.

Done when `but status -fv` shows the branch carrying exactly the planned commits in order and no WIP, and none of the ticket's paths remain in `but diff`.

## 5. Stopping a ticket

A ticket stops when one of its subagents fails, when a match fails, or when one of its `but` writes fails.

For each stopped ticket:

1. Stop its running subagent, if any, and stop every ticket that depends on it, transitively.
2. If it has a branch, commit its claimed paths still in `but diff` as `wip(#<ticket-number>)` on that branch, then `but move <branch> --unstack`.
3. Record the ticket, its branch, and the reason.

The rest of the spec keeps running.

## 6. Gate

`but unapply` every stopped ticket's branch, so the working tree is the top of the stack. Build the packages the stack touches, then run the repo's documented typecheck and test commands, scoped to the apps and packages it touches.

Done when every command is green. A red gate skips step 7.

## 7. Pull requests

Resume every stack ticket's implementer at once with the PR message of [`briefs/implementer.md`](briefs/implementer.md).

Then, bottom-up, for each branch:

1. Write its PR message as the title line, a blank line and the description to a file outside the repo, so it never lands in `but diff`.
2. `but pr new <branch> -F <file>`.
3. `gh pr edit <branch> --add-assignee @me`.

Done when `gh pr view <branch> --json assignees,baseRefName` shows every stack branch assigned to the user, with the branch below it as base.

## 8. Summary

Report:

- the stack bottom-up, the order to review it in, each branch with its PR link;
- a red gate's failing command and its errors, in place of the links;
- every stopped ticket with its unapplied branch and reason;
- each implementer's final report, leaving out its Decisions outside the spec when its PR carries them;
- every path left in `but diff` other than hook files.

## 9. Feedback

The repo stays in workspace mode. For each piece of feedback on a PR:

1. Resume that ticket's implementer with the feedback message of [`briefs/implementer.md`](briefs/implementer.md), and resume its HITL questions with the HITL message.
2. Match its `Files:` list, then `but commit -b <branch> -m "<message>" <file-ids>`: always a new commit on top of the branch, leaving published commits untouched.
3. `but push <top-branch>`, without `--with-force` or `--skip-force-push-protection`.
4. Resume the implementer with the PR message of [`briefs/implementer.md`](briefs/implementer.md), write its answer to a file outside the repo, and `gh pr edit <branch> --title "<title>" --body-file <file>`.

Done when `but status -fv` shows the new commit on its branch, the branches above restacked on it, nothing left unpushed, and the PR's description covering the fix.

## 10. Teardown

Offer the teardown whenever the review looks finished, and on the user's go-ahead `but unapply` every applied stack, then run `but teardown --checkout-to <original-branch>`, so no stack stays marked in the workspace, and `git branch -D gitbutler/workspace gitbutler/target`. Then `git fetch` and report the branch the working tree is on, how many commits it is behind its upstream or that it has no upstream, and the stack branches still in the repo.
