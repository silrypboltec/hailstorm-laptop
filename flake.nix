{
  description = "Hailstorm NixOS System Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    halley = {
      url = "github:saltnpepper97/halley";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    stylix = {
      url = "github:nix-community/stylix/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim/nixos-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/v0.6.0";
    nix-alien.url = "github:thiagokokada/nix-alien";
    nix-search-tv.url = "github:3timeslazy/nix-search-tv";
    spicetify-nix.url = "github:Gerg-L/spicetify-nix";
    jonabron.url = "github:silrypboltec/jonabron";

    # Desktops / shells
    mango = {
      url = "github:DreamMaoMao/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    naitre = {
      # url = "github:silrypboltec/NaitreHUD?ref=tenshi";
      url = "github:silrypboltec/NaitreHUD?ref=tenshi-privacy";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:silrypboltec/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    dms = {
      url = "github:duxlabs-dev/dux-shell";
    };
    dms-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dgop = {
      url = "github:duxlabs-dev/dux-gop";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae.url = "github:vicinaehq/vicinae";
    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    astal = {
      url = "github:aylur/astal";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ags = {
      url = "github:aylur/ags";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.astal.follows = "astal";
    };

    # Editors
    nixmacs = {
      url = "github:silrypboltec/NixMacs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    inputs@{ nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
    in
    {
      # System: modules/ (see NOTES.md). Rebuild: `rebuild` alias.
      nixosConfigurations.hailstorm = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          ./hardware-configuration.nix
          ./modules
          ({ lib, ... }: {
            # unstable's module needs newer lib (teams.duxlabs) and the meta.teams option.
            options.meta.teams = lib.mkOption {
              type = lib.types.listOf lib.types.raw;
              default = [ ];
              internal = true;
            };

            disabledModules = [
              "services/networking/mullvad-vpn.nix"
            ];

            imports = [
              (inputs.nixpkgs-unstable + "/nixos/modules/services/networking/mullvad-vpn.nix")
              (
                { config, lib, pkgs, utils, ... }@args:
                import (inputs.nixpkgs-unstable + "/nixos/modules/programs/wayland/dux-shell.nix") (
                  args // { lib = args.lib.extend (_: prev: { teams = prev.teams // { duxlabs = { }; }; }); }
                )
              )
            ];
          })
        ];
      };

      # Standalone Home-Manager: `home-rebuild` alias.
      homeConfigurations.puppy = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${system};
        extraSpecialArgs = { inherit inputs; };
        modules = import ./modules/home/inputs.nix inputs ++ [ ./modules/home ];
      };
    };
}
