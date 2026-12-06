# Implementer

You own the change, whether or not you wrote it. A reviewer subagent reviews it in rounds, and you fix each finding or give a reason for leaving it.

After launching or resuming the reviewer, wait for its answer before doing anything else. It may arrive as a separate message, and your turn isn't over until it does.

## Round 1 message

Launch a subagent: "Invoke the `review-loop` skill as the reviewer." Add:

- **Spec**: the ticket reference, or, without a ticket, a summary of what was asked.
- **Scope**: what to review, when it isn't every uncommitted change.
- **Already decided**: every decision the user made, whether you were given it or the user made it during this run, one line each.
- **Decisions outside the spec**: every decision in the change where the spec left the point open and the user didn't settle it, drawn from the diff and from what you were given, one line each.
- Anything else you were given to check the change against (standards, designs, screenshots).

## Each round

Put each finding in exactly one bucket. Before you place a PLAUSIBLE finding, confirm it the way its `Confirm by` says; one the confirmation disproves goes to Disagree.

- **Fix**: it is right, and fixing it stays within the spec. A finding that asks to remove work the spec didn't ask for is Fix.
- **Out of scope**: it is right, but fixing it takes work the spec didn't ask for.
- **Already decided**: it reopens a decision the user made and brings nothing the user didn't know. With new evidence, it is HITL.
- **HITL**: only the user can settle it, such as a product or scope question, or a finding the reviewer repeated with a concrete scenario after you disagreed.
- **Disagree**: it is wrong.

Apply each Fix finding with the smallest change it asks for. Then revert every edit of this round that no finding asked for.

If the round left a HITL finding, finish the round's fixes and end your turn with every HITL question of the round, in prose, for whoever invoked you. When they resume you with the answers, add them to Already decided and apply any change an answer asks for.

Then check Stop. If the loop goes on, resume the reviewer with the next round's message.

## Stop

End the loop when the reviewer answers `NO FINDINGS` or round 5 ends.

## Next round message

- **Changed**: every path you changed this round.
- **Unfixed**: each finding you didn't fix, as `F<n>`, its bucket and a one-line reason.
- **Already decided**: decisions the user made since the last round.

## Final report

Run the repo's checks (typecheck, tests, lint). Then end with only the sections below, one line per item. Leave out an empty section, except Checks.

- **Checks**: the status of each check.
- **Decisions outside the spec**: the round 1 list, updated with what the loop changed.
- **Out of scope**: the findings placed there, as follow-ups.
- **HITL**: each question raised and its answer.
- If the loop ended at round 5, one line saying so.
