{ inputs, pkgs, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;
  emacs-wayland = pkgs.writeShellScriptBin "emacs-wayland" ''
    exec ${pkgs.emacs.override { withPgtk = true; }}/bin/emacs "$@"
  '';
  emacs-x11 = pkgs.writeShellScriptBin "emacs-x11" ''
    exec ${pkgs.emacs}/bin/emacs "$@"
  '';
  kwriteconfig = "${pkgs.unstable.kdePackages.kconfig}/bin/kwriteconfig6";
  dolphin = pkgs.unstable.kdePackages.dolphin;
in
{
  environment.variables = {
    EDITOR = "nixmacs-wayland";
    VISUAL = "nixmacs-wayland";
    PAGER = "less";
    TERMINAL = "kitty";
  };
  environment.pathsToLink = [
    "/share/nvim"
    "/share/gtksourceview-5"
    "/share/org.kde.syntax-highlighting"
    "/share/vscode"
    "/share/bat"
    "/share/kitty"
  ];
  environment.systemPackages = [
    emacs-wayland
    emacs-x11
    inputs.nix-alien.packages.${system}.default
    inputs.nix-search-tv.packages.${system}.default
    pkgs.unstable.kdePackages.dolphin-plugins
    pkgs.unstable.kdePackages.ffmpegthumbs
    pkgs.unstable.kdePackages.kconfig
    pkgs.unstable.kdePackages.qt5compat
    (pkgs.writeShellScriptBin "dolphin" ''
      ${kwriteconfig} \
        --file kdeglobals \
        --group General \
        --key ColorScheme \
        'Dank Shell (matugen) Dark'

      exec ${dolphin}/bin/dolphin --new-window "$@"
    '')
  ]
  ++ (with pkgs; [
    fishPlugins.autopair
    fishPlugins.foreign-env
    os-prober
    nickel
    wget
    irssi
    home-manager
    osuLazerLatest
    epdfinfoPkg
    libelf
    gnumake
    gcc
  ]);
  xdg = {
    portal = {
      enable = true;
      wlr = {
        enable = true;
      };
      extraPortals = with pkgs; [
        xdg-desktop-portal-gtk
        kdePackages.xdg-desktop-portal-kde
      ];
      config = {
        common = {
          default = [ "gtk" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
        };
        naitre = {
          default = [ "gtk" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
          "org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
        };
      };
    };
    mime = {
      enable = true;
      defaultApplications =
        let
          set =
            app: types:
            builtins.listToAttrs (
              map (t: {
                name = t;
                value = app;
              }) types
            );
        in
        set "feh.desktop" [
          "image/png"
          "image/jpeg"
          "image/jpg"
          "image/webp"
        ]
        // set "mpv.desktop" [
          "video/mp4"
          "video/webm"
          "video/mkv"
          "video/mov"
        ]
        // {
          "application/pdf" = "zathura.desktop";
          "inode/directory" = "org.kde.dolphin.desktop";
          "application/x-gnome-saved-search" = "org.kde.dolphin.desktop";
          # "inode/directory" = "thunar.desktop";
        };
    };
  };
}
