{ config, lib, pkgs, ... }:

{
  home.packages = lib.optional (!pkgs.stdenv.hostPlatform.isDarwin) pkgs.ghq;

  home.file."ghq/github.com/sora-ichigo/wantedly".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.obsidian/wantedly";
  home.file."ghq/github.com/sora-ichigo/personal".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.obsidian/personal";
  home.file."ghq/github.com/sora-ichigo/memo".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.obsidian/memo";
}
