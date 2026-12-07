---
name: revisa
description: "Review someone's GitHub PR: draft prioritised comments for discussion, then post the chosen ones inline. Use when asked to review a PR by number or URL."
---

# PR Review

## Step 1 — Fetch PR Data

```bash
gh pr view <number> --json title,body,files,baseRefName,headRefName,headRefOid
gh pr diff <number>
```

Do not rely only on the diff. When changed code references logic outside the diff, read the full local file. Also read `CLAUDE.md` (if present) and sample existing code to understand project conventions before analysing.

## Step 2 — Analyse

See `references/review-criteria.md` for full criteria, priorities, and blocking/non-blocking defaults.

Core principles:
- Prioritise user-facing correctness above internal quality
- Never flag style or lint — that is CI's job
- Judge consistency against the existing codebase, not generic standards

Zero comments is a complete review. A sound PR usually earns none, one or two —
the gates below set the count, so let the count fall where it falls.

### Draft gates

A candidate reaches the draft by passing four gates. One miss drops it whole;
a softer label does not rescue it.

1. **Reachable** — the failing scenario runs on data the system actually
   produces. Break the code with an input you found in the codebase, not one
   you invented.
2. **Owned** — this PR introduces the behaviour or makes it worse. Check the
   base branch whenever the surrounding code predates the diff.
3. **Undeclared** — the PR description, a TODO, or the new tests already
   account for it. Where they do, take it up in the summary instead. The tests
   an author writes encode the contract they intended: a case they leave out is
   usually a scope decision.
4. **Actionable** — you can name the defect or the change in one sentence, and
   the author does something different after reading it. Reserve the draft for
   comments that end in a fix or a decision.

Verify every correctness claim against the real code — run it, or trace it in
the full file. That proves the mechanism exists; gate 1 is what proves it
matters.

## Step 3 — Draft Output

Produce the draft in this exact structure. A review with nothing to raise ends at the summary:

```
## PR #<number>: <title>

<2-3 lines describing what the PR does>

**Verdict**: ✅ LGTM / ⚠️ Approve with comments / ❌ Changes required
**Critical issues**: <brief list, or "none">
<Optional: one-liner praise only if genuinely notable>

**LGTM** — no significant issues found
```

When comments survive the gates, they follow the summary, grouped by file:

```
---

### `path/to/file.ext`

[#1] **issue** · `path/to/file.ext:45-48`
<Name the defect or the change, in one or two sentences>
```

Rules:
- Print the draft once every candidate has been through the four gates
- Order files logically (core logic first, periphery last) — no need to explain the order
- Each comment gets a sequential ID `[#N]` across all files
- Use conventional comments labels (`issue`, `suggestion`, `nitpick`, `thought`, `question`, `note`) but write descriptions in natural prose
- Always show exact file path + line range for every comment
- No praise in individual comments — executive summary only, brief

## Step 4 — Discussion

After the draft, engage in free-form discussion. Hold a comment you still believe in and say why; drop one whose objection lands, plainly and without re-litigating. Name the gate that failed when you drop it.

## Step 5 — Publish

When the user specifies which comments to post (e.g. "post 1, 3 and 5"):

**5a. Ask for the publication language** (English or Spanish) if not already specified. The draft preview is always in Spanish, but published comments can be in either language.

**MANDATORY: Read `references/comment-guidelines.md` now**, before formatting anything. Do not skip this — it defines tone, format, suggestion blocks, and decorations.

Then show the final text for all selected comments formatted in conventional comments format in the chosen language.

**5b. Confirmation loop — STOP AND WAIT:**

After showing the final text, **stop completely**. Do not verify line numbers, do not call any API, do not proceed in any way. Wait for an explicit "OK" from the user.

- `OK` → proceed to 5c
- `OK, but <change>` → apply the change, re-show, then proceed to 5c
- Anything else → apply changes, re-show updated comments, wait for confirmation

**"let's post", "publish that", selecting comments, or specifying a language is NOT an OK. Only the literal word "OK" (or "ok") triggers posting.**

**5c. Verify exact line numbers before posting:**

Never infer line numbers from the diff output — hunk headers and truncated context make manual counting error-prone. For every comment, fetch the full file from the PR branch and locate the target line:

```bash
gh api "repos/{owner}/{repo}/contents/{path}?ref={headRefName}" --jq '.content' | base64 -d | cat -n
```

Use the line numbers from that output, not from `gh pr diff`.

**5d. Post each comment as a standalone comment:**

```bash
# Get owner/repo
gh repo view --json owner,name -q '"\(.owner.login)/\(.name)"'

# Get latest commit SHA
gh pr view <number> --json headRefOid -q '.headRefOid'

# Inline comment on a specific line
# Use -F (not -f) for integer fields so gh sends them as numbers, not strings
gh api repos/{owner}/{repo}/pulls/<number>/comments \
  --method POST \
  -f body="<formatted comment text>" \
  -f commit_id="<headRefOid>" \
  -f path="<file path>" \
  -F line=<line number> \
  -f side="RIGHT"

# For multi-line comments, also add:
  -F start_line=<first line> \

# For file-level comments (no specific line)
gh pr comment <number> --body "<formatted comment text>"
```

Do NOT use `--approve` or `--request-changes`. Only post comments.
