{ pkgs, ... }:
{
  boot.kernelPackages = pkgs.linuxPackages;
  boot.kernelParams = [ "nvidia-drm.modeset=1" ];

  specialisation.rescue.configuration.boot.kernelParams = [ "systemd.unit=rescue.target" ];

  boot.loader = {
    timeout = 30;
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      efiInstallAsRemovable = false;
      useOSProber = true;
      timeoutStyle = "menu";
      configurationLimit = 10;
      extraConfig = ''
        set timeout=30
        terminal_input console
        terminal_output console
      '';
    };
  };
}
