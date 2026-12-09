# Implementer brief

Append [`shared-directory.md`](shared-directory.md) verbatim to the loop message.

## Loop message

Invoke the `review-loop` skill. Add:

- **Spec**: `<ticket reference>`.
- **Scope**: `but diff <branch>`, where the ticket's build is committed as a WIP on GitButler branch `<branch>`, plus the implementer's uncommitted changes.
- **Build summary**: the build subagent's final summary, verbatim, as input for Decisions outside the spec.
- **Already decided**: the user's replies to the questions this ticket's build escalated, one line each.

Add to your reviewer's round 1 message: "Other agents edit files outside the Scope in this working directory. A red check caused only by those files is not a finding. When a check needs an install or a build, say so in the round instead of running it."

After the sections of your final report, add a `Files:` section: every path you leave changed, relative to the repo root.

## HITL message

Keep the code as it stands, place each question in Unfixed as left for the user in the PR, and in your final report list it under Decisions outside the spec with the option you kept.

## Prune message

Invoke the `prune-comments` skill with `but diff <branch>` as its scope.

End your report with a `Files:` section: every path you created, modified or deleted, relative to the repo root.

## Plan message

Invoke the `commit` skill to plan this ticket's atomic commits, reading `but diff <branch>` wherever the skill reads `git status` or `git diff HEAD`. Run only its planning steps and answer with the plan: the orchestrator creates the commits with `but`, so leave the branches and the working tree as they are.

## PR message

Invoke the `github-pr` skill: the changes are `but diff <branch>` and this branch's commits in `but status -fv`. Add a `## Decisiones fuera de la spec` section, present even when empty, with the Decisions outside the spec of every final report you have sent for this ticket. Stop at its approval gate and answer with the title and the description; the orchestrator publishes them.

## Feedback message

Feedback on the PR of branch `<branch>`:

<the feedback>

Apply it, leaving it uncommitted, add it to Already decided, run a new review loop with the same reviewer, then send the final report. After its sections, add the commit message for the fix, a single-line `type(scope): description`, and a `Files:` section: every path you leave changed, relative to the repo root.
