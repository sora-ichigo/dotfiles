#!/usr/bin/env bash
set -u

picked=$(ghq list -p | grep -v -- '-worktrees/' | sed "s|^$HOME|~|" | fzf --reverse --border-label ' repository ') || exit 0
dir="${picked/#\~/$HOME}"
label=$(basename "$dir")

session=$(rex ls --json | jq -r --arg label "$label" 'first(.sessions[] | select(.label == $label) | .session_id) // empty')
if [ -z "$session" ]; then
  session=$(rex new "$label" --cwd "$dir" --json | jq -r '.session_id')
fi
rex do session.select session_id="$session"
