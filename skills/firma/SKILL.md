---
name: firma
description: "Sign what the agent publishes on the user's behalf with an AI-authorship note."
disable-model-invocation: true
---

# Firma

Put this note at the top of the text the user points to when they invoke the skill, or else of the text you are about to publish. No other text gets the note. On GitHub it is an alert block:

```
> [!NOTE]
> 🤖 **<model> replying on behalf of <name>**
```

On other sites, use the closest thing the site renders: a quote, or a bold line on its own where quotes do not render.

`<model>` is your own model name, such as `Claude Opus 5.5`. `<name>` is the first word of `git config user.name`; when that is empty, ask the user for their name. Write the note in the language of the text, so in Spanish it reads "respondiendo en nombre de <name>".
