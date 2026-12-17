{ pkgs, lib, dotfilesDirectory, ... }:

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
    ./programs/rex.nix
    ./programs/aerospace.nix
    ./programs/karabiner.nix
    ./programs/git-worktree-runner.nix
    ./programs/lazygit.nix
    ./programs/redis.nix
    ./programs/chrome.nix
    ./programs/ghq.nix
    ./programs/obsidian.nix
    ./programs/menubar.nix
    ./programs/keyboard.nix
    ./programs/sketchybar.nix
    ./programs/macskk.nix
  ];

  home.stateVersion = "24.05";

  programs.home-manager.enable = true;

  home.packages = import ./ignore.nix { inherit lib; } "${dotfilesDirectory}/packages.ignore" (with pkgs; [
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
    zoxide
    awscli2
    libpq
    uv
    google-cloud-sdk
    cloudflared
    android-tools

    # Docker (Colima + CLI)
    docker
    docker-compose
    colima
  ] ++ lib.optional (lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.terminal-notifier) pkgs.terminal-notifier);
}
