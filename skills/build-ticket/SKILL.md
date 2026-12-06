---
name: build-ticket
description: "Turn one ticket into atomic commits on its own branch and a PR assigned to the user."
disable-model-invocation: true
---

# Build ticket

Carry one ticket through a `build` subagent and a `review-loop` subagent to atomic commits on its own branch, then open its PR assigned to the user and hand it over. Subagents implement, review and commit; you hand the work from one to the next and own the PR. Invoking this skill is the user's go-ahead for the whole run: their one checkpoint is the review in step 4, and everything after it, push and PR included, runs on its own.

In a repo whose convention is to commit straight to the default branch, the commits land there and the push replaces the PR: steps 1 and 7 say how.

At any step, a product question a subagent escalates goes to the user, and its answer resumes that same subagent.

Translate everything a subagent sends you for the user into the user's language, and everything the user says for a subagent into English, changing nothing else.

## 1. Branch

`git status --porcelain` must be empty; anything else stops the run.

Fetch the ticket. In a straight-to-default repo, stay on the default branch. Otherwise, unless already on the ticket's branch, `git switch -c` it from the current branch, named by the repo's convention or `<ticket-id>-<kebab-case title>`: on another ticket's branch, the new one stacks on top.

## 2. Build

Launch a subagent: "Invoke the `build` skill with argument `<ticket reference>`."

Done when it reports the ticket implemented.

## 3. Review loop

Launch a subagent, the implementer: "Invoke the `review-loop` skill." Add:

- **Spec**: the ticket reference.
- **Already decided**: the user's answers to the questions the build escalated, one line each.
- **Build summary**: the build subagent's final summary, verbatim, as input for Decisions outside the spec.

Done when it sends its final report.

## 4. Review

Show the user the implementer's final report.

For each batch of changes and questions from the user, resume the implementer: "Apply: <the changes>. Answer: <the questions>. Add the changes to Already decided, run a new review loop with the same reviewer, then send the final report." Leave out Apply or Answer when it would be empty, and add nothing else to the message. Show the new report.

Done when the user OKs the report.

## 5. Prune

Resume the implementer: "Invoke the `prune-comments` skill."

Done when it reports typecheck and lint green.

## 6. Commit

Resume the implementer: "Invoke the `commit` skill."

Done when `git status --porcelain` is empty and the branch carries the planned commits.

## 7. Publish

In a straight-to-default repo, `git push`.

Otherwise, resume the implementer: "Invoke the `github-pr` skill, stop at its approval gate and answer with the title, the base and the description. If the run left evidence, such as screenshots or videos, end the description with a section that shows it, named and laid out as the repo's verification skill says; without one, embed each file by its path relative to the evidence folder." Write the description to a file outside the repo, `git push -u origin <branch>`, then `gh pr create --assignee @me --base <base> --title "<title>" --body-file <absolute path>`. When the description embeds evidence, run `gh pr create` from the evidence folder so gh resolves the relative paths, and add one `--attach` per file (the `gh-attach` skill if you have it). The user's OK in step 4 covers the upload.

Done when the user has the PR link and its base, or the pushed commits.

