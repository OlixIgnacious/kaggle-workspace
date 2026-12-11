# playground/ — Kaggle Playground learning notebooks

Practice material for ML interview prep (see [SESSION_HANDOFF.md](SESSION_HANDOFF.md) for teaching style and progress).
No leaderboard work. Each competition lives in its own folder (`s4e5/`, `s4e10/`, ...) with notebooks, notes and a git-ignored `data/`.

## Git flow

- `main`: stable, only receives merges from `develop` (via PR). Never commit directly.
- `develop`: integration branch. Never commit directly; merge feature branches via PR.
- `feature/<slug>`: new notebook, topic or note (e.g. `feature/s4e10-metrics-imbalance`). Branch from `develop`.
- `fix/<slug>`: corrections to existing notebooks/notes. Branch from `develop`.
- Commit messages: short imperative subject, optional body. **No Claude/Anthropic attribution** (no Co-Authored-By, no "Generated with" lines), in commits or PRs. A hook enforces this.
- Use the `/gitflow` skill for start / finish / release.

## Conventions

- Data (`*.csv`, `*.zip`, `*.parquet`) is never committed and Claude must not edit anything under `*/data/`.
- Python via `uv` from the repo root (`../.venv`). Notebook kernels start in the notebook's folder: load `data/train.csv`.
- Before committing a notebook, make sure it has no huge outputs (>1 MB) — clear them if so.
- Update [SESSION_HANDOFF.md](SESSION_HANDOFF.md) at the end of a session (`/update-handoff`).
- New competition folder: use `/new-competition`.

## Hooks (in `.claude/hooks/`)

- `guard-git.sh`: blocks commit/push/merge on `main`/`develop`, force pushes, attribution trailers, and non-gitflow branch names.
- `guard-files.sh`: blocks edits under `*/data/` and to `.env` files.
- `session-start.sh`: prints current branch and gitflow reminder.
