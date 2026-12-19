{ config, lib, pkgs, ... }:
{
  hardware = {
    bluetooth = {
      enable = true;
      package = pkgs.unstable.bluez;
      powerOnBoot = true;
    };
  };
}
