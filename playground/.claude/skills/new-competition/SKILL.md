---
name: new-competition
description: Scaffold a new Kaggle Playground competition folder (e.g. s5e1) in playground/ with notebook, notes and git-ignored data dir. Use for "/new-competition s5e1".
---

Argument: competition code like `s5e1`.
1. Make sure we're on a `feature/<code>-...` branch (else run the gitflow start steps first).
2. Create `playground/<code>/` with:
   - `<code>.ipynb`: title markdown cell (competition, task type, metric, link), then cells: imports, load `data/train.csv` (kernel starts in this folder), `.shape`, `.head()`, target distribution.
   - `notes.md`: sections Problem / Data / Concepts learned / Interview questions.
   - `data/` (empty; CSVs are git-ignored; download with `kaggle competitions download -c playground-series-<code>` or kagglehub, after asking the user).
3. Add a row for it to the Environment/Notebooks list in `SESSION_HANDOFF.md`.
4. Follow the teaching style in SESSION_HANDOFF.md section 1 (one small step at a time, explain new functions, ask for a guess first).
