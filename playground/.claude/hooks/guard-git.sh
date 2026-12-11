#!/usr/bin/env bash
# PreToolUse(Bash): enforce gitflow + no-attribution rule. Exit 2 = block.
cmd=$(python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("command",""))' 2>/dev/null)
[ -z "$cmd" ] && exit 0
block() { echo "gitflow guard: $1" >&2; exit 2; }

branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)

# Attribution in any commit / PR text
if echo "$cmd" | grep -Eiq 'git +(commit|tag)|gh +pr +(create|edit)'; then
  echo "$cmd" | grep -Eiq 'co-authored-by:? *claude|generated with.*claude|noreply@anthropic\.com|🤖 generated' \
    && block "no Claude/Anthropic attribution in commits or PRs. Remove it and retry."
fi

# Force push
echo "$cmd" | grep -Eq 'git +push.*(--force($|[ =])|-f( |$)|--force-with-lease)' \
  && block "force push is not allowed."

# Direct commits / merges / pushes on protected branches
if [ "$branch" = "main" ] || [ "$branch" = "develop" ]; then
  echo "$cmd" | grep -Eq 'git +(commit|merge|rebase|cherry-pick|am)( |$)' \
    && block "on '$branch'. Create a branch first: git switch -c feature/<slug> (use /gitflow start)."
  echo "$cmd" | grep -Eq 'git +push( +(-u|--set-upstream))?( +origin)?( +(main|develop))?$' \
    && block "push from '$branch' not allowed. Use a feature/fix branch and a PR."
fi
echo "$cmd" | grep -Eq 'git +push +[^|;&]*(origin +)?(HEAD:)?(main|develop)( |$)' \
  && block "pushing to main/develop directly is not allowed. Open a PR."

# Branch naming
if echo "$cmd" | grep -Eq 'git +(switch +-c|checkout +-b|branch) +[^ -]'; then
  name=$(echo "$cmd" | grep -Eo 'git +(switch +-c|checkout +-b|branch) +[^ ]+' | awk '{print $NF}')
  echo "$name" | grep -Eq '^(feature|fix|release)/[a-z0-9._-]+$|^(main|develop)$' \
    || block "branch '$name' must match feature/<slug>, fix/<slug> or release/<slug> (lowercase)."
fi
exit 0
