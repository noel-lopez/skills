# Review Criteria

## Priority Table

| Priority | Dimension | When to flag | Default label |
|---|---|---|---|
| P0 | **Correctness** — bugs, edge cases, error handling failures | Always | `issue (blocking)` |
| P0 | **Security** — unvalidated inputs, exposed sensitive data, broken auth | Always | `issue (blocking)` |
| P0 | **UX** — user-visible regressions, broken flows, swallowed errors | Always | `issue (blocking)` |
| P1 | **Performance** — only with evident user-facing impact | Concrete cases only | `issue` or `suggestion` depending on severity |
| P2 | **Design / SRP** — functions doing too many things, leaky abstractions | When genuinely harmful | `suggestion (non-blocking)` |
| P2 | **Legibility / Consistency** — naming, patterns inconsistent with codebase | When genuinely harmful | `suggestion (non-blocking)` |
| P2 | **Testability / Coverage** — missing tests for non-trivial logic | When the gap is meaningful | `nitpick` or `suggestion (non-blocking)` |
| P2 | **Scalability** — only for concrete, evident problems | Concrete cases only | `suggestion (non-blocking)` |
| P2 | **Tech debt** — implicit debt without justification | Always | `thought` or `nitpick` |
| Contextual | **Observability** — only if the project has a clear logging pattern the PR breaks | Pattern mismatch only | `suggestion (non-blocking)` |
| Never | **Style / lint** — formatting, naming conventions enforced by a linter | Never | — |

---

## Dimension Details

### Correctness (P0)
- Uncaught exceptions, missing null/undefined checks, wrong assumptions about data shape
- Async/await misuse, race conditions, off-by-one errors
- Error paths that don't propagate useful context, or that silently swallow failures

### Security (P0)
- User inputs reaching DB queries, shell commands, or file paths without validation
- Sensitive data (tokens, PII, secrets) logged or included in API responses
- Missing or bypassed authentication/authorization checks

### UX (P0)
- User-visible regressions: broken flows, missing loading/error states, silent failures
- Behaviour changes not mentioned in the PR description that affect end users

### Performance (P1 — concrete only)
Flag only when the impact is clear and specific:
- N+1 DB queries inside a loop
- Loading a large resource synchronously on a critical path
- Polling where a push/event mechanism exists

### Design / Single Responsibility (P2)
- Functions or modules doing too many unrelated things
- Abstractions that leak their implementation details to callers
- Changes that make future iteration significantly harder without good reason

### Legibility / Consistency (P2)
- Naming that conflicts with the established conventions of the existing codebase
- Code that is harder to read than it needs to be, without justification
- Patterns that diverge from the rest of the project without explanation

### Testability / Coverage (P2, low priority)
- Flag missing tests when the logic is non-trivial and a bug here would be costly
- Do not flag missing tests for trivial or purely declarative code
- Use `nitpick` or `suggestion`, never `blocking`

### Scalability (P2 — concrete only)
Flag only when there is a specific, demonstrable problem:
- A query without pagination over a collection that will clearly grow
- An in-memory accumulation that would blow up with realistic data volumes

### Tech Debt (P2)
- **Implicit debt** (no justification in code, PR, or comments): flag as `thought` or `nitpick`
- **Explicit debt** (TODO comment, linked ticket, or "next steps" in the PR description): acknowledge context, do not flag as an issue
- If the PR description mentions planned follow-up that would address the debt, note it and move on

### Observability (contextual)
- Only raise if the project has an established, consistent logging or tracing pattern AND the PR introduces non-trivial logic that does not follow it
- Do not suggest adding observability in the abstract or for simple CRUD paths
