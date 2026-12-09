---
name: merge-stack
description: "Merge a chain of approved stacked PRs into an integration branch and open one PR from it to the default branch, so the chain ships in one deployment train."
disable-model-invocation: true
---

# Merge stack

Merge a chain of approved PRs, each based on the one below, into an **integration branch**. Then open one PR from that branch to the repo's default branch, called `<default>` below. `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name` prints its name. The user merges the PR by hand, and the whole chain ships in one deployment train.

Every write (the `git/refs` call, `gh pr edit`, `gh pr merge`, `gh pr create`, `gh stack unstack`) runs only after the user's OK for that command, except step 5, where one OK covers the whole loop.

## 1. Map the chain

Start from the PR given, or from the current branch's PR, and follow `baseRefName` down to `<default>`:

```bash
b=<top-branch>; while :; do j=$(gh pr list --head "$b" --state open --json number,baseRefName,reviewDecision,latestReviews,mergeStateStatus,headRefOid --jq '.[0]'); [ -z "$j" ] && break; echo "$j"; b=$(jq -r .baseRefName <<<"$j"); [ "$b" = <default> ] && break; done
```

Record the top PR's `headRefOid` now, because GitHub deletes its branch when it merges. Then check:

- The bottom PR's base is `<default>`. Otherwise the chain breaks where the loop stopped, so report that PR.
- Every PR is open, with no conflicts, and approved. `reviewDecision` is empty when the base branch requires no review. In that case, look for an approval in `latestReviews`.
- `gh api 'repos/{owner}/{repo}' --jq '{allow_merge_commit, delete_branch_on_merge}'` returns `true` for both. Without admin rights both come back `null`, so ask the user to confirm the two settings.

Show the user the chain from bottom to top. Done when they confirm it.

## 2. Unstack

A native GitHub stack forbids changing a PR's base and rejects `gh pr merge`. Check the bottom PR:

```bash
gh api graphql -F owner='{owner}' -F name='{repo}' -F number=<bottom> -f query='query($owner:String!, $name:String!, $number:Int!){ repository(owner:$owner, name:$name){ pullRequest(number:$number){ stack { number size } } } }'
```

If `stack` is not null, run `gh stack unstack <stack.number>`.

## 3. Integration branch

Name it `<slug>-stack-merge`, with the slug taken from the chain's spec, else from the top PR's title. Keep ticket IDs out of the name if the repo's automation reads them from branch names, since it would act on that ticket. Create it at the bottom PR's merge-base with `<default>`, so the bottom PR's diff does not change:

```bash
sha=$(gh api 'repos/{owner}/{repo}/compare/<default>...<bottom-branch>' --jq .merge_base_commit.sha)
gh api 'repos/{owner}/{repo}/git/refs' -f ref='refs/heads/<integration-branch>' -f sha="$sha"
```

## 4. First merge and PR

Run `gh pr edit <bottom> --base <integration-branch>`, then `gh pr merge <bottom> --merge`. GitHub retargets the next PR on its own, so poll `gh pr view <next> --json baseRefName` until it prints the integration branch. Now open the PR, not as a draft. GitHub rejects a PR with no commits, so it can't exist before this merge. Translate the template below into the language of the repo's PRs, else the user's known preference, else the language you speak with the user. Link the spec's ticket when there is one:

```bash
gh pr create --assignee @me --base <default> --head <integration-branch> --title "<Spec name> stack merge" --body-file - <<'EOF'
Integration branch for the <spec> stack (<ticket link>). It has no changes of its own. Every commit is already reviewed and approved in one of the PRs below.

This PR ships the whole stack to production in a single deployment train.

1. #<pr>
...
EOF
```

## 5. Merge the rest

Run [`scripts/merge-chain.sh`](scripts/merge-chain.sh) `<integration-branch> <pr2> ... <top>`. On a `STOP`, report that line and wait for the user.

## 6. Verify and hand off

- `gh api 'repos/{owner}/{repo}/compare/<top-headRefOid>...<integration-branch>' --jq '.files|length'` returns `0`. Anything else means the integration branch differs from the top PR, so stop and show the user those files.
- If the repo deploys or routes by labels, wait for any labelling workflow to finish, then check that the PR's labels are the union of the chain's. Report any missing or extra label to the user, who decides what to do.

Then tell the user what is left for them in GitHub:
- Wait for CI and the required approvals.
- Merge with **Create a merge commit**. GitHub remembers the last method used, and squash would leave a single commit for the whole chain.
- Updating from `<default>` is optional when there are no conflicts.
