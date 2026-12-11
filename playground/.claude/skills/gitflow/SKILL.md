---
name: gitflow
description: Gitflow for the playground project. Use for "/gitflow start <slug>", "/gitflow finish", "/gitflow release", or whenever the user wants to start work, commit, open a PR or merge into develop/main.
---

Branches: `main` (stable) <- `develop` (integration) <- `feature/<slug>` | `fix/<slug>`. Never commit on main/develop (hooks block it). No Claude/Anthropic attribution in commits or PRs.

## start <slug> [fix]
1. `git status -s` — if dirty on main/develop, tell the user and carry the changes onto the new branch.
2. `git fetch origin`; if `develop` doesn't exist locally/remote, create it from `main`.
3. `git switch -c feature/<slug> develop` (or `fix/<slug>`). Slug: lowercase, hyphens, e.g. `s4e10-metrics-imbalance`.

## finish
1. `git status`; review `git diff` — check no `data/` files, no outputs > 1 MB in notebooks.
2. Stage specific files (not `git add -A`), commit: short imperative subject, no attribution trailer.
3. Ask before pushing. Then `git push -u origin <branch>` and `gh pr create --base develop` with a short summary (what notebook/topic, key result). No "Generated with" footer.
4. Never merge the PR unless the user explicitly says so; use squash merge then, and delete the branch.

## release
1. Ensure `develop` is clean and pushed. Ask for confirmation.
2. `gh pr create --base main --head develop --title "Release <date>"` summarizing merged features. Merge only on explicit user approval (merge commit, not squash); keep `develop`.
