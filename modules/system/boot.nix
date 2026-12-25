{ pkgs, ... }:
{
  boot = {
    kernelPackages = pkgs.linuxPackages;
    kernelParams = [
      "nvidia-drm.modeset=1"
    ];
    loader = {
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
  };
  specialisation = {
    rescue = {
      configuration = {
        boot = {
          kernelParams = [
            "systemd.unit=rescue.target"
          ];
        };
      };
    };
  };
}
