{
  inputs = {
    ryoku = {
      url = "github:ryoku-dev/Ryoku-on-NixOS/unstable-dev";
    };

    # TEMPORARY: nixos-unstable is broken right now (quickshell patch
    # regression at Dec revisions, waifu2x/patchelf crash at the Oct pin),
    # so the root tracks the stable 26.11 channel instead.
    # To resume auto-tracking unstable, replace this with:
    #   nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    sls-steam = {
      url = "github:AceSLS/SLSsteam";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcord = {
      url = "github:4evy/nixcord/3cc16a5520810b84b3ebb21416402d3a0620ad34";
    };
  };

  # Include outputs arguments
  outputs = { ryoku, zen-browser, sls-steam, nixpkgs, home-manager, nixcord, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      specialArgs = {
        inherit inputs;
      };

      modules = [
        ./ryoku.nix
        ryoku.nixosModules.default
        ./modules/ryoku.nix
        ./configuration.nix

        home-manager.nixosModules.home-manager

        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;

          home-manager.backupFileExtension = "backup";

          home-manager.extraSpecialArgs = {
            inherit inputs;
          };

          home-manager.users.anno = import ./home.nix;
        }
      ];
    };
  };
}
