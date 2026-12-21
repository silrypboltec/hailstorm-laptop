# Wayland compositors (Naitre HUD, MangoWC) and their shells/launchers.
{ inputs, pkgs, ... }:
{
  wayland = {
    windowManager = {
      naitre = {
        enable = true;
        modularize = {
          enable = true;
          # Old: exec-once=dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=wlroots
          # The new dbus command below used to use XDG_CURRENT_DESKTOP=naitre, trying wlroots first.
          additional = ''
            exec-once=sh -c 'dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=wlroots && systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP && systemctl --user start graphical-session.target'
            exec-once=wlr-randr --output eDP-1 --scale 1.15 --mode 1920x1080
            exec-once=wl-paste --watch cliphist store
            exec-once=dex --autostart environment naitre
            exec-once=gammastep -l 52.520008:13.404954 -t 4000:4000
            exec-once=dms run
            exec-once=vicinae server
            exec-once=sway-audio-idle-inhibit
            exec=xwayland-satellite :0
          '';
        };
        scripts = {
          exit = {
            enable = true;
            launcher = "vicinae";
            keybind = "Alt+Shift,x";
          };
          pavucontrol = {
            enable = true;
            keybind = "SUPER,a";
          };
          vicinaeDmenuRun = {
            enable = true;
            keybind = "SUPER,f";
          };
        };
      };
      mango = {
        enable = false;
        settings = builtins.readFile ../../files/config/mango/config.conf;
        autostart_sh = ''
          wl-paste --watch cliphist store &
          dex --autostart environment mango &
          swaybg -i /home/puppy/Pictures/gruvbox_pokemon_marnie_wp_dark.png -m fill &
          gammastep -l 52.520008:13.404954 -t 4000:4000 &
          dunst &
          noctalia-shell &
          vicinae server &
        '';
      };
    };
  };
  services = {
    vicinae = {
      enable = true;
      systemd = {
        enable = true;
        autoStart = true;
        environment.USE_LAYER_SHELL = 1;
      };
      extensions = with inputs.vicinae-extensions.packages.${pkgs.stdenv.hostPlatform.system}; [
        bluetooth
        nix
        niri
        pulseaudio
        process-manager
      ];
    };
    flameshot = {
      enable = true;
      settings = {
        General = {
          useGrimAdapter = true;
          disabledGrimWarning = true;
          savePath = "/home/puppy/Pictures/screenshots";
          saveAsFileExtension = ".png";
          disabledTrayIcon= false;
          copyPathAfterSave= true;
          uploadWithoutConfirmation= false;
        };
      };
    };
  };
  programs = {
    noctalia-shell = {
      enable = true;
      package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };
  };
}
