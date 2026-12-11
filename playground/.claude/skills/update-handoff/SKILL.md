---
name: update-handoff
description: Update playground/SESSION_HANDOFF.md at the end of a session with progress, results and next steps. Use for "/update-handoff" or when the user says they're wrapping up.
---

1. Read `SESSION_HANDOFF.md` and `git log --oneline -10` / `git diff --stat` to see what changed this session.
2. Update: the "Last updated" date, the Notebooks list, the "What is done" table (topic, notebook, key result with numbers), and the next-steps section. Keep existing structure and the teaching-style section intact.
3. Only record results that were actually run; say so if something wasn't.
4. Leave it as an uncommitted change (or commit on the current feature branch if asked). No attribution lines.
