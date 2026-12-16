#!/bin/bash
set -eu

cd "$(dirname "$0")"
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
export OBSIDIAN_ROOT=$workdir/vaults
export OBSIDIAN_REMOTE_BASE=$workdir/remotes
export OBSIDIAN_CONFIG=$workdir/app/obsidian.json
export PATH=$workdir/bin:$PATH

mkdir -p "$workdir/bin"
cat >"$workdir/bin/pgrep" <<'EOF'
#!/bin/bash
[[ "$*" == '-x Obsidian' ]] && exit "${OBSIDIAN_RUNNING:-1}"
exit 2
EOF
chmod +x "$workdir/bin/pgrep"

fail() {
  printf '%s\n' "$1" >&2
  exit 1
}

make_remote() {
  local repo=$1 branch=$2 src=$workdir/src/$1
  git init -q -b "$branch" "$src"
  printf '%s\n' '.obsidian/appearance.json' >"$src/.gitignore"
  printf '%s\n' "$repo note" >"$src/note.md"
  git -C "$src" add .
  git -C "$src" commit -q -m init
  git clone -q --bare "$src" "$OBSIDIAN_REMOTE_BASE/$repo.git"
}

registered_paths() {
  jq -r '[.vaults[].path] | sort | join(",")' "$OBSIDIAN_CONFIG"
}

make_remote memo main
make_remote personal trunk
make_remote wantedly main

mkdir -p "$OBSIDIAN_ROOT/memo/.obsidian"
printf '%s\n' shared >"$workdir/appearance.json"
ln -s "$workdir/appearance.json" "$OBSIDIAN_ROOT/memo/.obsidian/appearance.json"
git init -q "$OBSIDIAN_ROOT/personal"
git -C "$OBSIDIAN_ROOT/personal" remote add origin "$workdir/stale.git"

output=$(OBSIDIAN_RUNNING=0 bash obsidian.sh 2>"$workdir/stderr")
[[ $output == $'memo: 取得しました\npersonal: 取得しました\nwantedly: 取得しました' ]] || fail "初回の出力が違う: $output"
[[ $(cat "$workdir/stderr") == *'Obsidian が起動中'* ]] || fail 'Obsidian の起動中に警告しない'
[[ ! -e $OBSIDIAN_CONFIG ]] || fail 'Obsidian の起動中に登録ファイルを書いた'

for pair in memo:main personal:trunk wantedly:main; do
  repo=${pair%%:*} branch=${pair#*:} dir=$OBSIDIAN_ROOT/$repo
  [[ $(cat "$dir/note.md") == "$repo note" ]] || fail "$repo のノートが取得されていない"
  [[ $(git -C "$dir" rev-parse --abbrev-ref HEAD) == "$branch" ]] || fail "$repo のブランチが $branch でない"
  [[ $(git -C "$dir" rev-parse --abbrev-ref '@{upstream}') == "origin/$branch" ]] || fail "$repo が origin/$branch を追跡していない"
  [[ $(git -C "$dir" remote get-url origin) == "$OBSIDIAN_REMOTE_BASE/$repo.git" ]] || fail "$repo の remote が違う"
done
[[ -L $OBSIDIAN_ROOT/memo/.obsidian/appearance.json ]] || fail '共通設定のリンクが消えた'

mkdir -p "$(dirname "$OBSIDIAN_CONFIG")"
printf '%s\n' '{"vaults":{"other":{"path":"/other","ts":1,"open":true}},"theme":"dark"}' >"$OBSIDIAN_CONFIG"
printf '%s\n' local >"$OBSIDIAN_ROOT/memo/note.md"
output=$(bash obsidian.sh)
[[ $output == $'memo: 取得済み\npersonal: 取得済み\nwantedly: 取得済み\nmemo: Obsidian に登録しました\npersonal: Obsidian に登録しました' ]] || fail "2 回目の出力が違う: $output"
[[ $(cat "$OBSIDIAN_ROOT/memo/note.md") == local ]] || fail '取得済みの vault を書き換えた'
[[ $(registered_paths) == "/other,$OBSIDIAN_ROOT/memo,$OBSIDIAN_ROOT/personal" ]] || fail "登録された vault が違う: $(registered_paths)"
[[ $(jq -r '.theme + " " + (.vaults.other.open | tostring)' "$OBSIDIAN_CONFIG") == 'dark true' ]] || fail '既存の設定を消した'
jq -e '[.vaults[] | select(.path != "/other") | .ts | numbers] | length == 2' "$OBSIDIAN_CONFIG" >/dev/null || fail 'ts が数値でない'

output=$(OBSIDIAN_RUNNING=0 bash obsidian.sh 2>"$workdir/stderr")
[[ $output == $'memo: 取得済み\npersonal: 取得済み\nwantedly: 取得済み' ]] || fail "3 回目の出力が違う: $output"
[[ ! -s $workdir/stderr ]] || fail "登録済みなのに Obsidian の起動中に警告した: $(cat "$workdir/stderr")"
[[ $(jq '.vaults | length' "$OBSIDIAN_CONFIG") == 3 ]] || fail '同じ vault を二重に登録した'

rm -rf "$OBSIDIAN_REMOTE_BASE/wantedly.git" "$OBSIDIAN_ROOT/wantedly"
if bash obsidian.sh >/dev/null 2>&1; then
  fail '取得に失敗しても成功を返した'
fi

printf '%s\n' 'obsidian: 5 tests passed'
