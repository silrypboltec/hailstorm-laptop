# Package sets: `pkgs.unstable` and the local derivations in files/packages.
{ config, inputs, ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      unstable = import inputs.nixpkgs-unstable {
        system = prev.stdenv.hostPlatform.system;
        config.allowUnfree = config.nixpkgs.config.allowUnfree or false;
      };

      grok-cli-custom = final.callPackage ../files/packages/grok-cli { };
      osuLazerLatest = final.callPackage ../files/packages/osuLazerLatest.nix { };
      epdfinfoPkg = final.callPackage ../files/packages/epdfinfo { };

      # Fonts (only cartographCF and gnutypewriter are installed, see system/fonts.nix)
      cartographCF = final.callPackage ../files/packages/cartographCF { };
      gnutypewriter = final.callPackage ../files/packages/gnutypewriter { };
      synapsian = final.callPackage ../files/packages/synapsian { };
      karamarea = final.callPackage ../files/packages/karamarea { };
      templeos = final.callPackage ../files/packages/templeosFont { };
    })
  ];
}
