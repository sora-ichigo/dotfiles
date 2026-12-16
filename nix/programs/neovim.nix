{ config, dotfilesDirectory, pkgs, ... }:

{
  home.packages = [ pkgs.neovim ];

  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfilesDirectory}/config/.config/nvim";
}
