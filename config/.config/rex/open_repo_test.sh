#!/usr/bin/env bash
set -u

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

mkdir -p "$WORKDIR/bin"
cat >"$WORKDIR/bin/ghq" <<EOF
#!/usr/bin/env bash
printf '%b' "\${FAKE_REPOS:-}"
EOF
cat >"$WORKDIR/bin/fzf" <<EOF
#!/usr/bin/env bash
cat >"$WORKDIR/fzf_input.log"
if [ -z "\${FAKE_PICK:-}" ]; then
  exit 130
fi
echo "\$FAKE_PICK"
EOF
cat >"$WORKDIR/bin/rex" <<EOF
#!/usr/bin/env bash
if [ "\$1" = "ls" ]; then
  printf '%s' "\${FAKE_SESSIONS:-{\"sessions\":[]\}}"
  exit 0
fi
echo "\$*" >>"$WORKDIR/rex.log"
if [ "\$1" = "new" ]; then
  echo '{"session_id":"session:created"}'
fi
EOF
chmod +x "$WORKDIR"/bin/*

PASS=0
FAIL=0

run() {
  rm -f "$WORKDIR"/*.log
  HOME=/home/u FAKE_REPOS="$1" FAKE_PICK="$2" FAKE_SESSIONS="$3" PATH="$WORKDIR/bin:$PATH" bash "$SCRIPT_DIR/open_repo.sh"
}

log() {
  cat "$WORKDIR/$1.log" 2>/dev/null
}

check() {
  if [ "$2" = "$3" ]; then
    PASS=$((PASS + 1))
    printf '  \033[32mok\033[0m   %s\n' "$1"
  else
    FAIL=$((FAIL + 1))
    printf '  \033[31mFAIL\033[0m %s\n' "$1"
    printf '       expected: %q\n       actual:   %q\n' "$2" "$3"
  fi
}

echo "open_repo.sh"

REPOS='/home/u/ghq/github.com/a/dotfiles\n/home/u/ghq/github.com/a/dotfiles-worktrees/feature\n/home/u/ghq/github.com/b/app\n'

run "$REPOS" "~/ghq/github.com/b/app" '{"sessions":[{"session_id":"session:dot","label":"dotfiles"}]}'
check "worktree を除き、ホームを ~ にしてリポジトリを fzf に渡す" \
  "$(printf '%s\n' '~/ghq/github.com/a/dotfiles' '~/ghq/github.com/b/app')" \
  "$(log fzf_input)"

run "$REPOS" "~/ghq/github.com/a/dotfiles" '{"sessions":[{"session_id":"session:other","label":"app"},{"session_id":"session:dot","label":"dotfiles"}]}'
check "同じ名前のセッションがあれば作らずにそこへ移る" \
  "do session.select session_id=session:dot" \
  "$(log rex)"

run "$REPOS" "~/ghq/github.com/b/app" '{"sessions":[{"session_id":"session:dot","label":"dotfiles"}]}'
check "セッションがなければリポジトリで作ってから移る" \
  "$(printf '%s\n' 'new app --cwd /home/u/ghq/github.com/b/app --json' 'do session.select session_id=session:created')" \
  "$(log rex)"

run "$REPOS" "" '{"sessions":[]}'
check "fzf を閉じたら何もしない" "" "$(log rex)"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
