{ inputs, pkgs, ... }:
let
  sessionVars = builtins.concatStringsSep " " [
    "PATH" "WAYLAND_DISPLAY" "DISPLAY" "XDG_CURRENT_DESKTOP" "XDG_SESSION_TYPE" "XDG_SESSION_DESKTOP"
    "MANGO_INSTANCE_SIGNATURE" "NAITRE_INSTANCE_SIGNATURE"
    "QT_QPA_PLATFORM" "QT_QPA_PLATFORMTHEME" "QT_WAYLAND_DISABLE_WINDOWDECORATION" "GDK_BACKEND"
    "MOZ_ENABLE_WAYLAND" "NIXOS_OZONE_WL" "ELECTRON_OZONE_PLATFORM_HINT" "OZONE_PLATFORM"
    "SDL_VIDEODRIVER" "_JAVA_AWT_WM_NONREPARENTING" "WINDOW_MANAGER"
  ];
  sessionBootstrap = pkgs.writeShellScript "naitre-session-bootstrap" ''
    exec > >(${pkgs.systemd}/bin/systemd-cat -t naitre-session) 2>&1
    set -x
    ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd ${sessionVars}
    ${pkgs.systemd}/bin/systemctl --user import-environment ${sessionVars}
    ${pkgs.systemd}/bin/systemctl --user start naitre-session.target
  '';
in
{
  # Programs that start with NaitreHUD, included by config.AKUTEN and config.conf
  # Old Autostart Commands:
  #   exec-once=island toggle
  #   exec-once=island reserve
  xdg.configFile."naitre/session.conf".text = ''
    exec-once=${sessionBootstrap}
    exec-once=nixmacs-wayland --fg-daemon
    exec-once=wl-paste --watch cliphist store
    exec-once=dex --autostart environment naitre
    exec-once=gammastep -l 52.520008:13.404954 -t 4000:4000
    exec-once=sway-audio-idle-inhibit
    exec=xwayland-satellite :0
  '';
  wayland = {
    windowManager = {
      naitre = {
        enable = true;
        akuma = {
          enable = true;
        };
        systemd = {
          enable = true;
          variables = [
            "PATH"
            "WAYLAND_DISPLAY"
            "DISPLAY"
            "XDG_CURRENT_DESKTOP"
            "XDG_SESSION_TYPE"
            "XDG_SESSION_DESKTOP"
            "MANGO_INSTANCE_SIGNATURE"
            "NAITRE_INSTANCE_SIGNATURE"
            "QT_QPA_PLATFORM"
            "QT_QPA_PLATFORMTHEME"
            "QT_WAYLAND_DISABLE_WINDOWDECORATION"
            "GDK_BACKEND"
            "MOZ_ENABLE_WAYLAND"
            "NIXOS_OZONE_WL"
            "ELECTRON_OZONE_PLATFORM_HINT"
            "OZONE_PLATFORM"
            "SDL_VIDEODRIVER"
            "_JAVA_AWT_WM_NONREPARENTING"
            "WINDOW_MANAGER"
            "XCURSOR_THEME"
            "XCURSOR_SIZE"
          ];
        };
        modularize = {
          enable = true;
          # config.conf is only read while akuma is off
          additional = "source=~/.config/naitre/session.conf";
        };
        scripts = {
          exit = {
            enable = false;
            launcher = "vicinae";
            keybind = "Alt+Shift,x";
          };
          pavucontrol = {
            enable = false;
            keybind = "SUPER,a";
          };
          vicinaeDmenuRun = {
            enable = false;
            keybind = "SUPER,f";
          };
        };
      };
    };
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
    vicinae = {
      enable = false;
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
