{
  inputs = {
    ryoku = {
      # Track `main`, the coherent, maintainer-tested line.
      url = "github:ryoku-dev/Ryoku-on-NixOS/main";
    };

    # Root nixpkgs follows ryoku's nixpkgs so the whole tree shares one
    # revision (ryoku is the source of truth). To instead track a channel
    # directly, replace this with:
    #   nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs.follows = "ryoku/nixpkgs";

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
      url = "github:4evy/nixcord";
    };

    # Ryoport is sourced from its own flake (a self-contained Go module)
    # instead of through Ryoku-dev/ryomarket's packaged apps subtree. That
    # subtree's bundled nix/ryoku-apps.nix still imports the old
    # nix/packages/ryoku-ryovm-helpers.nix path, which no rev of
    # Ryoku-dev/ryoku now provides (the file was renamed to ryoku-helpers.nix
    # in the same commit that shipped ryoport) — so the ryoport-via-ryomarket
    # build is broken upstream. Pulling the ryoport package directly sidesteps
    # it.
    ryoport = {
      url = "github:Ryoku-dev/ryoport";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Include outputs arguments
  outputs = { ryoku, zen-browser, sls-steam, nixpkgs, home-manager, nixcord, ryoport, ... }@inputs: {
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
