{ inputs, ... }:
let
  localImports = [
    ./system
    ./services
    ./programs
    ./users
    ./home-manager.nix
    ./packages.nix
  ];
in
{
  imports = with inputs; [
    # Home-Manager
    inputs.home-manager.nixosModules.home-manager

    # Wayland Compositors
    inputs.naitre.nixosModules.naitre
    inputs.mango.nixosModules.mango
    inputs.halley.nixosModules.default

    # Unsorted
    inputs.spicetify-nix.nixosModules.default
    inputs.stylix.nixosModules.stylix

    # Nix-Related
    inputs.nix-index-database.nixosModules.nix-index
    inputs.nix-flatpak.nixosModules.nix-flatpak

    # Dank-Material-Shell
    inputs.dms.nixosModules.dank-material-shell
    inputs.dms-plugin-registry.nixosModules.default
  ]
  ++ localImports;
}
