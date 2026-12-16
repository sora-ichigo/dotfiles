#!/bin/bash
set -eu

cd "$(dirname "$0")"
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

export BOOTSTRAP_FIXTURES=$workdir
export BOOTSTRAP_LOG=$workdir/calls
export HOME=$workdir/home
export HOMEBREW_PREFIX=$workdir/homebrew
export PATH=$workdir/bin:/usr/bin:/bin
mkdir -p "$HOME" "$workdir/bin"

cat >"$workdir/mock" <<'EOF'
#!/bin/bash
set -eu
name=${0##*/}
printf '%s %s\n' "$name" "$*" >>"$BOOTSTRAP_LOG"
case "$name:$1" in
  uname:-s) printf '%s\n' Darwin ;;
  curl:--proto)
    [[ $5 == https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh ]]
    [[ $6 == -o ]]
    cp "$BOOTSTRAP_FIXTURES/install-brew" "$7"
    ;;
  brew:shellenv) ;;
  brew:install) [[ "$*" == 'install git gh ghq' ]] ;;
  gh:auth)
    case "$2" in
      status) exit "${AUTH_STATUS:-0}" ;;
      login) exit "${LOGIN_STATUS:-0}" ;;
      *) exit 1 ;;
    esac
    ;;
  git:ls-remote) exit "${SSH_STATUS:-0}" ;;
  ghq:get) [[ $GHQ_ROOT == "$HOME/ghq" ]] ;;
  *) exit 1 ;;
esac
EOF
chmod +x "$workdir/mock"
for command in uname curl gh git ghq; do
  ln -s "$workdir/mock" "$workdir/bin/$command"
done

cat >"$workdir/install-brew" <<'EOF'
set -eu
printf '%s\n' 'Homebrew installer' >>"$BOOTSTRAP_LOG"
mkdir -p "$HOMEBREW_PREFIX/bin"
ln -s "$BOOTSTRAP_FIXTURES/mock" "$HOMEBREW_PREFIX/bin/brew"
EOF

assert_calls() {
  local expected=$1
  diff -u <(printf '%s\n' "$expected") "$BOOTSTRAP_LOG"
  : >"$BOOTSTRAP_LOG"
}

remote=ssh://git@github.com/sora-ichigo/dotfiles.git
brew_calls=$'brew shellenv bash\nbrew install git gh ghq'
login_call='gh auth login --hostname github.com --git-protocol ssh --web'
status_call='gh auth status --hostname github.com'
ssh_call="git ls-remote --exit-code $remote HEAD"
checkout_call="ghq get $remote"

output=$(AUTH_STATUS=1 bash bootstrap.sh)
[[ $output == *"cd $HOME/ghq/github.com/sora-ichigo/dotfiles" ]]
sed -E 's@(-o) .*@\1 <installer>@' "$BOOTSTRAP_LOG" >"$workdir/normalized"
mv "$workdir/normalized" "$BOOTSTRAP_LOG"
assert_calls "uname -s
curl --proto =https --tlsv1.2 -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh -o <installer>
Homebrew installer
$brew_calls
$status_call
$login_call
$checkout_call"

bash bootstrap.sh >/dev/null
assert_calls "uname -s
$brew_calls
$status_call
$ssh_call
$checkout_call"

SSH_STATUS=128 bash bootstrap.sh >/dev/null
assert_calls "uname -s
$brew_calls
$status_call
$ssh_call
$login_call
$checkout_call"

if AUTH_STATUS=1 LOGIN_STATUS=1 bash bootstrap.sh >/dev/null; then
  printf '%s\n' 'GitHub の認証失敗時に続行した' >&2
  exit 1
fi
assert_calls "uname -s
$brew_calls
$status_call
$login_call"

printf '%s\n' 'bootstrap: 4 tests passed'
