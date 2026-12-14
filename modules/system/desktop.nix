# Display manager, Wayland compositors and X11 window managers.
{ lib, pkgs, ... }:
{
  # GNOME and Plasma both set this; pick one.
  programs.ssh.askPassword = lib.mkForce "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";

  programs = {
    mango.enable = true;
    naitre.enable = true;
    niri.enable = true;
    xwayland.enable = true;
  };

  services = {
    desktopManager = {
      gnome.enable = true;
      plasma6.enable = true;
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
    xkb.layout = "us";
    windowManager.xmonad = {
      enable = true;
      enableContribAndExtras = true;
    };
    windowManager.i3 = {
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
}
