#!/usr/bin/env bash
# SessionStart: show branch + reminder (stdout is added to context).
b=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
echo "Git branch: $b. Gitflow: branch from develop as feature/<slug> or fix/<slug>; never commit on main/develop; no Claude attribution in commits/PRs. See playground/CLAUDE.md."
if [ "$b" = "main" ] || [ "$b" = "develop" ]; then echo "WARNING: on protected branch '$b'. Run /gitflow start before making changes."; fi
exit 0
