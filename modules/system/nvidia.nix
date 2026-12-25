# Nvidia Kepler (K2100M) + Intel iGPU, PRIME sync.
{ config, ... }:
{
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
  };

  nixpkgs = {
    config = {
      nvidia = {
        acceptLicense = true; # required
      };
    };
  };
  services = {
    xserver = {
      videoDrivers = [
        "nvidia"
      ];
    };
  };

  hardware.nvidia = {
    open = false; # non-free drivers
    modesetting = {
      enable = true; # required for Wayland
    };
    nvidiaPersistenced = true;
    powerManagement = {
      enable = true; # laptop battery
    };
    package = config.boot.kernelPackages.nvidiaPackages.legacy_470; # Kepler
    prime = {
      sync = {
        enable = true; # can be replaced by offload (needs more testing)
      };
      intelBusId = "PCI:0:2:0"; # lspci | grep VGA
      nvidiaBusId = "PCI:1:0:0";
    };
  };
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    # WLR_NO_HARDWARE_CURSORS = "1"; # uncomment if the cursor is invisible/glitchy
  };
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text =
    builtins.toJSON {
      rules = [
        {
          pattern = {
            feature = "procname";
            matches = [ "niri" ];
          };
          profile = "Limit free buffer pool on Wayland compositors";
        }
      ];
      profiles = [
        {
          name = "Limit free buffer pool on Wayland compositors";
          settings = [
            {
              key = "GLVidHeapReuseRatio";
              value = 0;
            }
            {
              key = "GLUseEGL";
              value = 0;
            }
          ];
        }
      ];
    };
}
