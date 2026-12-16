{
  description = "Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      username = builtins.getEnv "USER";
      homeDirectory = builtins.getEnv "HOME";
      checkout = builtins.getEnv "DOTFILES_DIR";
      dotfilesDirectory =
        if checkout != "" then checkout
        else "${homeDirectory}/ghq/github.com/sora-ichigo/dotfiles";
    in
    {
      homeConfigurations.default = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${builtins.currentSystem};
        extraSpecialArgs = { inherit dotfilesDirectory; };
        modules = [
          ./home.nix
          { home = { inherit username homeDirectory; }; }
        ];
      };
    };
}
