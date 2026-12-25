{ inputs, pkgs, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs pkgs; };
    sharedModules = import ./home/inputs.nix inputs;
    users = {
      puppy = import ./home;
    };
  };
}
