# dotfiles

My development environment setup dotfiles

## Supported OS

- macOS (Darwin)

## Tools

- [Nix](https://nixos.org/) with [Home Manager](https://github.com/nix-community/home-manager) for declarative package and configuration management
- [Homebrew](https://brew.sh/) with Brewfile for macOS GUI applications

## 新しい Mac のセットアップ

ターミナルで次を実行する。Homebrew がなければ公式インストーラーを起動し、Git・GitHub CLI・ghq を入れる。GitHub CLI の案内に沿ってブラウザでログインし、SSH 公開鍵を登録すると、`ghq get` で本体を取得する。

```sh
bootstrap=$(mktemp)
curl --proto '=https' --tlsv1.2 -fsSL \
  https://raw.githubusercontent.com/sora-ichigo/dotfiles/master/bootstrap.sh -o "$bootstrap" &&
  /bin/bash "$bootstrap"
rm -f "$bootstrap"
```

取得後に dotfiles へ移動して設定を適用する。

```sh
cd ~/ghq/github.com/sora-ichigo/dotfiles
make nix          # Install Nix packages and apply Home Manager configuration
PATH="/opt/homebrew/bin:/usr/local/bin:$PATH" make brew
make secrets      # Generate ~/.secrets from 1Password references
make claude-code  # Set up Claude Code plugins and MCP servers
make obsidian     # Fetch Obsidian vaults and register them in Obsidian (quit Obsidian first)
```

macOS の Git・GitHub CLI・ghq は Homebrew で管理する。Redis は Home Manager がパッケージと launchd の起動設定を管理する。

## Directory Structure

```
.
├── bootstrap.sh           # Prepare Homebrew and GitHub SSH access, then fetch dotfiles with ghq
├── install.sh              # Setup script for Nix and Home Manager
├── obsidian.sh             # Fetch Obsidian vaults into ~/.obsidian and register them in Obsidian
├── config/                 # Application configuration files (symlinked to $HOME)
├── nix/                    # Nix flake and Home Manager configuration
│   ├── flake.nix          # Nix flake definition
│   ├── home.nix           # Home Manager configuration
│   └── programs/          # Per-program Nix configurations
└── Brewfile               # Homebrew packages (GUI apps)
```
