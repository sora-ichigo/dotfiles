{ config, lib, ... }:

let
  shared = "${config.home.homeDirectory}/ghq/github.com/sora-ichigo/dotfiles/config/obsidian";
  vaults = [ "memo" "personal" ];
  sharedConfigs = [
    "snippets"
    "themes"
    "hotkeys.json"
    "appearance.json"
    "community-plugins.json"
    "core-plugins.json"
    "types.json"
    "page-preview.json"
    "backlink.json"
    "canvas.json"
    "plugins/cm-editor-syntax-highlight-obsidian"
    "plugins/darlal-switcher-plus"
    "plugins/keyboard-analyzer"
    "plugins/obsidian-git"
    "plugins/obsidian-vimrc-support"
    "plugins/quick-explorer"
    "plugins/settings-search"
    "plugins/obsidian-excalidraw-plugin/main.js"
    "plugins/obsidian-excalidraw-plugin/manifest.json"
    "plugins/obsidian-excalidraw-plugin/styles.css"
  ];
  link = path: config.lib.file.mkOutOfStoreSymlink "${shared}/${path}";
  vaultFiles = vault:
    lib.listToAttrs (map (name: lib.nameValuePair ".obsidian/${vault}/.obsidian/${name}" { source = link name; }) sharedConfigs)
    // { ".obsidian/${vault}/.obsidian.vimrc".source = link ".obsidian.vimrc"; };
in
{
  home.file = lib.mkMerge (map vaultFiles vaults);
}
