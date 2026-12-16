#!/bin/bash
set -eu

root=${OBSIDIAN_ROOT:-$HOME/.obsidian}
remote_base=${OBSIDIAN_REMOTE_BASE:-ssh://git@github.com/sora-ichigo}
config=${OBSIDIAN_CONFIG:-$HOME/Library/Application Support/obsidian/obsidian.json}

for repo in memo personal wantedly; do
  dir=$root/$repo
  if git -C "$dir" rev-parse --verify -q HEAD >/dev/null 2>&1; then
    printf '%s: 取得済み\n' "$repo"
    continue
  fi
  mkdir -p "$dir"
  git -C "$dir" init -q
  git -C "$dir" remote remove origin 2>/dev/null || true
  git -C "$dir" remote add origin "$remote_base/$repo.git"
  git -C "$dir" fetch -q origin
  git -C "$dir" remote set-head origin --auto >/dev/null
  git -C "$dir" checkout -q --track "$(git -C "$dir" symbolic-ref --short refs/remotes/origin/HEAD)"
  printf '%s: 取得しました\n' "$repo"
done

missing=()
for vault in memo personal; do
  if [[ ! -s $config ]] || ! jq -e --arg path "$root/$vault" 'any(.vaults[]?; .path == $path)' "$config" >/dev/null; then
    missing+=("$vault")
  fi
done
((${#missing[@]})) || exit 0

if pgrep -x Obsidian >/dev/null; then
  printf '%s\n' 'Obsidian が起動中のため vault を登録しませんでした。Obsidian を終了してから make obsidian をもう一度実行してください。' >&2
  exit 0
fi

mkdir -p "$(dirname "$config")"
[[ -s $config ]] || printf '{}\n' >"$config"
for vault in "${missing[@]}"; do
  dir=$root/$vault
  id=$(od -An -N8 -tx1 /dev/urandom | tr -d ' \n')
  jq --arg id "$id" --arg path "$dir" --argjson ts "$(($(date +%s) * 1000))" \
    '.vaults[$id] = {path: $path, ts: $ts}' "$config" >"$config.tmp"
  mv "$config.tmp" "$config"
  printf '%s: Obsidian に登録しました\n' "$vault"
done
