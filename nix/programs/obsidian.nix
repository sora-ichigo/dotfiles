{ config, lib, ... }:

let
  shared = "${config.home.homeDirectory}/ghq/github.com/sora-ichigo/dotfiles/config/obsidian";
  vaults = [ "memo" "personal" ];
  sharedConfigs = [
    "plugins"
    "snippets"
    "themes"
    "hotkeys.json"
    "appearance.json"
    "community-plugins.json"
    "core-plugins.json"
    "app.json"
    "types.json"
    "page-preview.json"
    "backlink.json"
    "canvas.json"
  ];
  link = path: config.lib.file.mkOutOfStoreSymlink "${shared}/${path}";
  vaultFiles = vault:
    lib.listToAttrs (map (name: lib.nameValuePair ".obsidian/${vault}/.obsidian/${name}" { source = link name; }) sharedConfigs)
    // { ".obsidian/${vault}/.obsidian.vimrc".source = link ".obsidian.vimrc"; };
in
{
  home.file = lib.mkMerge (map vaultFiles vaults);
}
