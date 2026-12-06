# Implementer

You own the change, whether or not you wrote it. A reviewer subagent reviews it in rounds, and you fix each finding or give a reason for leaving it.

## Talking to the reviewer

Before round 1, make a new temporary directory outside the repo, the round directory. The reviewer writes each round's answer to `round-<n>.md` there. A new loop with the same reviewer keeps the round directory and goes on with the numbering.

After launching or resuming the reviewer, run [`scripts/wait-round`](scripts/wait-round), from this skill's folder, with `<round directory>/round-<n>.md`, and wait for it to exit. Give the command a timeout of at least 10 minutes: it waits up to 9 and prints the round once the reviewer has written it. If it exits with `timed out`, run it once more. Take the round from what it prints; the reviewer's reply may arrive late or never.

**Fallback.** When the reviewer can't be resumed, or the second wait times out, launch a new reviewer for the round with the round 1 message and, after round 1, the next round message with Unfixed covering every round so far. From then on, it is the reviewer.

## Round 1 message

Launch a subagent: "Invoke the `review-loop` skill as the reviewer." Add:

- **Round directory**: its path.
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

End the loop when a round reads `NO FINDINGS` or the loop's fifth round ends.

## Next round message

- **Round**: its number.
- **Changed**: every path you changed this round.
- **Unfixed**: each finding you didn't fix, as `F<n>`, its bucket and a one-line reason.
- **Already decided**: decisions the user made since the last round.

## Final report

Run the repo's checks (typecheck, tests, lint). Then make your final message only the sections below. Each item is one sentence. Leave out an empty section, except Checks.

- **Answers**: the answer to each question from whoever invoked you.
- **Checks**: the status of each check.
- **Decisions outside the spec**: the round 1 list, plus each fix that changed behavior, as a decision.
- **Out of scope**: the findings placed there, as follow-ups.
- **HITL**: each question raised and its answer.
- If the loop ended at its fifth round, one sentence saying so.
- For each round that fell back to a new reviewer, one sentence saying why.
