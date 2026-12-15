{ config, pkgs, lib, ... }:

{
  imports = [
    ./programs/bash.nix
    ./programs/git.nix
    ./programs/gh.nix
    ./programs/starship.nix
    ./programs/tmux.nix
    ./programs/neovim.nix
    ./programs/zsh.nix
    ./programs/mise.nix
    ./programs/direnv.nix
    ./programs/claude-code.nix
    ./programs/codex.nix
    ./programs/wezterm.nix
    ./programs/rex.nix
    ./programs/btop.nix
    ./programs/gh-dash.nix
    ./programs/aerospace.nix
    ./programs/git-worktree-runner.nix
    ./programs/lazygit.nix
    ./programs/hunk.nix
    ./programs/crit.nix
    ./programs/redis.nix
    ./programs/chrome.nix
    ./programs/ghq.nix
    ./programs/obsidian.nix
    ./programs/menubar.nix
    ./programs/sketchybar.nix
    ./programs/macskk.nix
  ];

  home.stateVersion = "24.05";

  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    ripgrep
    fd
    jq
    yq
    wget
    curl
    htop
    fzf
    gnused
    bat
    delta
    coreutils
    libffi
    nnn
    zoxide
    awscli2
    lua5_1
    luarocks
    libpq
    redis
    ghq
    fvm
    uv
    google-cloud-sdk
    cloudflared

    # Docker (Colima + CLI)
    docker
    docker-compose
    colima

  ] ++ lib.optional (lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.terminal-notifier) pkgs.terminal-notifier;
}
