{ config, lib, ... }:
{
  networking = {
    hostName = "hailstorm";
    networkmanager = {
      enable = true;
    };
    firewall = {
      checkReversePath = lib.mkForce false;
      trustedInterfaces = [
        "tailscale0"
        config.services.tailscale.interfaceName
      ];
      allowedUDPPorts = [
        config.services.tailscale.port
      ];
    };
  };
  services = {
    resolved = {
      enable = true;
    };
  };
}
