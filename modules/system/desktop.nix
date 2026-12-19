# Display manager, Wayland compositors and X11 window managers.
{ lib, pkgs, ... }:
{
  # shortcut: halley's module sets an option only in newer nixpkgs; declared as a no-op on 25.11, drop once nixpkgs is bumped.
  imports = [
    {
      options.systemd.user.services = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule {
            options.enableDefaultPath = lib.mkOption {
              type = lib.types.bool;
              default = true;
            };
          }
        );
      };
    }
  ];

  programs = {
    naitre = {
      enable = true;
    };
    halley = {
      enable = true;
    };
    niri = {
      enable = true;
    };
    mango = {
      enable = false;
    };
    xwayland = {
      enable = true;
    };
    ssh = {
      askPassword = lib.mkForce "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";
    };
  };
  services = {
    desktopManager = {
      gnome = {
        enable = true;
      };
      plasma6 = {
        enable = true;
      };
    };
    displayManager = {
      gdm = {
        enable = true;
        wayland = true;
      };
      defaultSession = "naitre"; # alternative: "niri"
    };
  };
  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
    };
    windowManager = {
      xmonad = {
        enable = true;
        enableContribAndExtras = true;
      };
      i3 = {
        enable = true;
        package = pkgs.i3-rounded;
        extraPackages = with pkgs; [
          dmenu
          i3status
          i3blocks
          autotiling
          polybarFull
          picom
          betterlockscreen
          dunst
          libnotify
        ];
      };
    };
  };
}
