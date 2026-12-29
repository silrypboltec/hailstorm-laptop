{ inputs, pkgs, ... }:
{
  wayland.windowManager.naitre = {
    enable = true;
    extraPackages = [
      inputs.draugr.packages.${pkgs.stdenv.hostPlatform.system}.draugr
    ];
    startup = [
      "nixmacs-wayland --fg-daemon"
      "wl-paste --watch cliphist store"
      "dex --autostart environment naitre"
      "gammastep -l 52.520008:13.404954 -t 4000:4000"
      "sway-audio-idle-inhibit"
    ];
    reload = [
      "xwayland-satellite :0"
    ];
  };
  services = {
    durios = {
      enable = true;
      systemd = {
        enable = true;
        autoStart = true;
        environment.USE_LAYER_SHELL = 1;
      };
    };
    flameshot = {
      enable = true;
      settings = {
        General = {
          useGrimAdapter = true;
          disabledGrimWarning = true;
          savePath = "/home/puppy/Pictures/Screenshots";
          saveAsFileExtension = ".png";
          disabledTrayIcon= false;
          copyPathAfterSave= true;
          uploadWithoutConfirmation= false;
        };
      };
    };
  };
}
