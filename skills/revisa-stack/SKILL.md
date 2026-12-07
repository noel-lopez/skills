---
name: revisa-stack
description: Reviews a whole GitHub stack against its spec — one /revisa subagent per PR, then a big-picture filter of their findings.
disable-model-invocation: true
---

# Stack Review

Input: a stack (`#N`, `N` or a `…/stacks/N` URL) and the spec's ticket reference.

1. Resolve the stack. `#N` is a stack number, not a PR:
   `gh api "repos/$(gh repo view --json nameWithOwner -q .nameWithOwner)/stacks/<N>" --jq '.pull_requests[] | [.number, (if .merged_at then "merged" else .state end), .html_url, .title] | @tsv'`
   Open PRs get reviewed; merged ones are context.
2. Fetch the spec as the relevant ticket, through the issue tracker convention.
3. Launch one subagent per open PR, all at once, with the prompt exactly `/revisa <PR URL>`.
4. Supervise: with the whole stack and the spec in view, clear the false issues a single-PR reviewer raises for lack of the big picture, and add cross-PR findings no single reviewer can see. Adding nothing is a complete supervision — raise only what is worth the author's time.
5. Report the comments worth posting, numbered across the whole stack.
6. Load the `revisa` skill and continue from its Step 4 with the comments reported in step 5. Only the literal "OK" approves posting, even after `/firma`. Publishing runs in this session.
