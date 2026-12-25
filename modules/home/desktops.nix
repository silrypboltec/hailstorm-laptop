# Wayland compositors (Naitre HUD, MangoWC) and their shells/launchers.
{ inputs, pkgs, ... }:
let
  # Compositor env (env= in main.conf) never reaches systemd user units (vicinae, portals, ...) on its own; push it once at startup.
  sessionVars = builtins.concatStringsSep " " [
    "PATH" "WAYLAND_DISPLAY" "DISPLAY" "XDG_CURRENT_DESKTOP" "XDG_SESSION_TYPE" "XDG_SESSION_DESKTOP"
    "MANGO_INSTANCE_SIGNATURE" "NAITRE_INSTANCE_SIGNATURE"
    "QT_QPA_PLATFORM" "QT_QPA_PLATFORMTHEME" "QT_WAYLAND_DISABLE_WINDOWDECORATION" "GDK_BACKEND"
    "MOZ_ENABLE_WAYLAND" "NIXOS_OZONE_WL" "ELECTRON_OZONE_PLATFORM_HINT" "OZONE_PLATFORM"
    "SDL_VIDEODRIVER" "_JAVA_AWT_WM_NONREPARENTING" "WINDOW_MANAGER"
  ];
  # Script instead of an inline `sh -c '...'`: the compositor's exec-once does not honour nested quotes. Logs to journal (-t naitre-session).
  sessionBootstrap = pkgs.writeShellScript "naitre-session-bootstrap" ''
    exec > >(${pkgs.systemd}/bin/systemd-cat -t naitre-session) 2>&1
    set -x
    ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd ${sessionVars}
    ${pkgs.systemd}/bin/systemctl --user import-environment ${sessionVars}
    ${pkgs.systemd}/bin/systemctl --user start naitre-session.target
  '';
in
{
  wayland = {
    windowManager = {
      naitre = {
        enable = true;
        modularize = {
          enable = true;
          # Old
          #   exec-once=dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=wlroots
          # Removed:
          #   exec-once=vicinae server
          #   exec-once=dms run
          # Removed WLR-Randr:
          #   exec-once=wlr-randr --output eDP-1 --scale 1.15 --mode 1920x1080
          additional = ''
            exec-once=${sessionBootstrap}
            exec-once=nixmacs-wayland --fg-daemon
            exec-once=island toggle
            exec-once=wl-paste --watch cliphist store
            exec-once=dex --autostart environment naitre
            exec-once=gammastep -l 52.520008:13.404954 -t 4000:4000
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
