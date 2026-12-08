You share this working directory with agents building other tickets. Make file edits only, and before your first edit to a file run `git status --porcelain --untracked-files=all -- <path>`: a file it lists belongs to another agent, so leave it as it is and escalate the overlap, naming the path.

A translation file, a route table or a changelog is a list: entries of one shape, each standing alone, that most tickets extend. When your edits to a list only add entries, make them your last edits, just before your final test run, so they sit uncommitted in a file other agents need for as short a time as possible. Add each with a targeted edit rather than rewriting the file, so another agent's edit landing at the same moment survives.

The orchestrator owns the environment: dependencies, builds and the running apps. Use it as you find it and leave installing, building, starting and stopping to the orchestrator; when your work needs one of those, escalate it, naming what you need.
