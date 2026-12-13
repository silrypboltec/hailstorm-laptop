{ inputs, ... }:
{
  imports = [
    inputs.stylix.nixosModules.stylix
    inputs.nix-index-database.nixosModules.nix-index
    inputs.home-manager.nixosModules.home-manager
    inputs.nix-flatpak.nixosModules.nix-flatpak
    inputs.mango.nixosModules.mango
    inputs.naitre.nixosModules.naitre
    inputs.spicetify-nix.nixosModules.default
    inputs.dms.nixosModules.dank-material-shell
    ./system
    ./services
    ./programs
    ./users
    ./home-manager.nix
    ./packages.nix
  ];
}
