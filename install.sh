#!/bin/bash
set -eu

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd -P)"
export DOTFILES_DIR
NIX_PROFILE=/nix/var/nix/profiles/default
NIX_ENV="$NIX_PROFILE/etc/profile.d/nix-daemon.sh"

if ! command -v nix >/dev/null && [ -r "$NIX_ENV" ]; then
  . "$NIX_ENV"
fi

if ! command -v nix >/dev/null; then
  echo "Installing Nix..."
  (
    set -o pipefail
    curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install --no-confirm
  )
  if [ -r "$NIX_ENV" ]; then
    . "$NIX_ENV"
  fi
fi

if [ "${CODESPACES:-}" = "true" ]; then
  if [ -x "$NIX_PROFILE/bin/nix-daemon" ] && ! pgrep -x nix-daemon > /dev/null; then
    echo "Starting nix-daemon..."
    sudo "$NIX_PROFILE/bin/nix-daemon" > /dev/null 2>&1 &
    echo "Waiting for nix-daemon socket..."
    for i in $(seq 1 30); do
      if [ -S /nix/var/nix/daemon-socket/socket ]; then
        echo "nix-daemon is ready."
        break
      fi
      sleep 1
    done
    if [ ! -S /nix/var/nix/daemon-socket/socket ]; then
      echo "Error: nix-daemon socket not available after 30 seconds."
      exit 1
    fi
  fi
fi

if ! command -v nix >/dev/null; then
  echo "Error: Nix installation failed."
  exit 1
fi

export USER="${USER:-$(id -un)}"
export NIX_CONFIG="${NIX_CONFIG:-}"$'\n''extra-experimental-features = nix-command flakes'
cd "$DOTFILES_DIR/nix"
echo "Applying Home Manager configuration for $USER..."
nix run --inputs-from . home-manager -- switch --impure -b backup --flake .#default
