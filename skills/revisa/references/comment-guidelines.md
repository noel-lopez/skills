# Comment guidelines

## Conventional Comments format

```
<label> [(decorations)]: <subject>

[discussion]
```

- **label**: Required. Signals intent immediately.
- **subject**: Required. One clear sentence with the main point.
- **decorations**: Optional. Add in parentheses after the label.
- **discussion**: Optional. Context, reasoning, or next steps. Keep short.

---

## Labels

| Label | Use when |
|---|---|
| `issue` | A concrete problem that needs addressing |
| `suggestion` | A proposed improvement with clear rationale |
| `question` | Genuine uncertainty about whether something is a problem |
| `nitpick` | Trivial but worth noting, always non-blocking |
| `thought` | An idea that surfaced during review, no action required |
| `note` | An important observation, always non-blocking |

---

## Decorations

Place after the label in parentheses:

| Decoration | Meaning |
|---|---|
| `(blocking)` | Must be resolved before merging |
| `(non-blocking)` | Nice to have, does not block |
| `(if-minor)` | Resolve only if the fix is trivial |

**Examples:**
```
issue (blocking): The token is used before it has been validated

suggestion (non-blocking): Consider extracting this into a reusable hook

nitpick (non-blocking): This could use optional chaining to simplify the null check
```

---

## Tone guidelines

Write as a thoughtful senior engineer: direct, kind, and concise. Sound like a real person wrote it, not a tool.

### Brevity and humility first

**The author has full context on their own code.** Your job is to point, not to explain. If you can say it in one sentence, stop there. Never explain what the code does, why it was written that way, or demonstrate that you've understood the problem in depth. That reads as condescending. State the concern and trust the author to take it from there.

**Don't prove you're right.** Avoid building a case for why the issue is an issue. If it's a clear bug, name it. If it's debatable, hedge. Don't include evidence or chain-of-reasoning to back up the comment. Verifying it is the author's job, not yours to pre-empt.

**One sentence beats three.** If the subject line is clear enough on its own, skip the discussion block. If you do add a discussion line, it should add something new, not restate or justify the subject.

#### Before / after

❌ Too long. It proves the point and explains the author's own code back to them:
```
nitpick: El parámetro `onOrderIdResolved` y la llamada en línea 29 son código muerto desde el punto de vista del trazado. `GenerateThumbnails` no hace ninguna llamada a un modelo de IA, por lo que `originalOrderId` se escribe en el AsyncLocalStorage store y nunca es leído por ningún span de tracing en este flujo. Además, al ser un request HTTP independiente del de `ProcessOrder`, el store no se comparte entre ambos. Si no hay planes de añadir llamadas AI a este caso de uso, el callback puede eliminarse.
```

✅ Concise. It points instead of explaining:
```
nitpick: creo que este callback no es necesario aquí, porque `GenerateThumbnails` no hace ninguna llamada a la IA y `originalOrderId` nunca llega a usarse en este flujo
```

---

❌ Too long. It explains context the author already has and cites another file as evidence:
```
issue (non-blocking): `location` aquí es `window.location`, no el location de React Router

El componente solo desestructura `pathname` y `state` de `useLocation()`, así que `location` en esta línea accede al global del browser. El mismo patrón existe en `ProductCardList.tsx` pero hecho correctamente, guardando el objeto completo. La solución: añadir `search` a la desestructuración en línea 44 y usarlo aquí: ...
```

✅ Direct. It names the problem and points to the fix:
```
issue (non-blocking): `location` aquí es `window.location` en lugar del location de React Router. Convendría desestructurar también `search` del `useLocation()` de línea 44 y usarlo aquí
```

---

### General rules

**Do:**
- Critique the code, not the author
- Be specific: name the exact variable, line, or behaviour
- Use hedged language for opinionable or stylistic things: "creo que", "me parece que", "no sé si", "quizás" (Spanish) or "I think", "might be worth", "not sure if" (English)
- Reserve assertive language for unambiguous bugs
- Match the register of a Slack message from a teammate, not a formal code review tool

**Avoid:**
- "you should", "you need to", "this is wrong", "this is bad"
- Filler phrases: "Great PR!", "Just a thought, but...", "Not a big deal, but..."
- Sounding like an AI: no bullet lists of every possible concern, no over-hedging
- Restating what the code does before critiquing it
- Explaining *why* the issue is an issue beyond what's necessary to name it
- Citing other files or prior patterns as evidence. Trust the author to draw the comparison themselves
- Stating opinions as facts. If something is debatable, frame it as such

---

## GitHub suggestion blocks

When you have a small, concrete code fix to propose, use GitHub's suggestion syntax so the author can apply it with one click:

````
suggestion (non-blocking): Use optional chaining to simplify the null check

```suggestion
const name = user?.profile?.name ?? 'Anonymous'
```
````

**Use suggestion blocks when:**
- The fix is a direct, contained change (1–5 lines)
- The intent is unambiguous
- No additional explanation is needed beyond the label

**Do NOT use suggestion blocks for:**
- Multi-file changes
- Refactors that depend on broader context
- Cases where multiple valid approaches exist and none is clearly better

---

## GitHub Markdown tips

- Inline code: use backticks, as in `` `myFunction()` ``
- Code blocks: use triple backticks with a language hint (` ```typescript `)
- Keep paragraphs short, because long blocks are hard to read in GitHub's UI
- Do not use HTML tags
- Use emoji only when they add clarity (e.g. ⚠️ for a warning)
- Line comments appear in the **Files changed** tab; general comments appear in **Conversation**
