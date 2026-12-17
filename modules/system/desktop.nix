# Display manager, Wayland compositors and X11 window managers.
{ lib, pkgs, ... }:
{
  programs = {
    naitre = {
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
