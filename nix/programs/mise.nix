{ pkgs, ... }:

let
  mise = pkgs.mise.overrideAttrs (finalAttrs: old: {
    version = "2026.12.9";
    src = pkgs.fetchFromGitHub {
      owner = "jdx";
      repo = "mise";
      tag = "v${finalAttrs.version}";
      hash = "sha256-uLh6MiC+ebL5haPahey5PmS9x+9aG3n4D/q5UUmgo2s=";
    };
    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      inherit (finalAttrs) pname version src;
      hash = "sha256-hVeYn4K+2Xu+8PV8p48cbZUD0AgkXHzBZPpLJnLJdyQ=";
    };
    doCheck = false;
    doInstallCheck = false;
  });
in
{
  home.packages = [ mise ];

  home.file.".config/mise/config.toml".source = ../../config/.config/mise/config.toml;
}
