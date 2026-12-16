{ lib, pkgs, ... }:

{
  home.packages = lib.optional (!pkgs.stdenv.hostPlatform.isDarwin) pkgs.gh;

  home.file.".config/gh/config.yml".source = ../../config/.config/gh/config.yml;
}
