#!/bin/bash
set -eu

if [[ $(uname -s) != Darwin ]]; then
  printf '%s\n' 'このスクリプトは macOS 用です。' >&2
  exit 1
fi

brew_prefix=${HOMEBREW_PREFIX:-/opt/homebrew}
if [[ -z ${HOMEBREW_PREFIX:-} && $(uname -m) == x86_64 ]]; then
  brew_prefix=/usr/local
fi
brew_bin=$(command -v brew || true)
brew_bin=${brew_bin:-$brew_prefix/bin/brew}

if [[ ! -x $brew_bin ]]; then
  installer=$(mktemp)
  trap 'rm -f "$installer"' EXIT
  curl --proto '=https' --tlsv1.2 -fsSL \
    https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh -o "$installer"
  /bin/bash "$installer"
fi

brew_env=$("$brew_bin" shellenv bash)
eval "$brew_env"
"$brew_bin" install git gh ghq

remote=ssh://git@github.com/sora-ichigo/dotfiles.git
if ! gh auth status --hostname github.com >/dev/null 2>&1 ||
  ! git ls-remote --exit-code "$remote" HEAD >/dev/null; then
  gh auth login --hostname github.com --git-protocol ssh --web
fi

export GHQ_ROOT=$HOME/ghq
ghq get "$remote"
printf '\ncd %q\n' "$GHQ_ROOT/github.com/sora-ichigo/dotfiles"
