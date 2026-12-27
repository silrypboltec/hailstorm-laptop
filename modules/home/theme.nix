{ lib, pkgs, ... }:
let
  fontSize = 13;
  cursor = {
    name = "DMZ-White";
    package = pkgs.vanilla-dmz;
    size = 32;
  };
in
{
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = lib.mkForce "prefer-dark";
    };
  };
  stylix = {
    enable = true;
    targets.firefox.enable = true;
    image = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/silrypboltec/hailstorm-laptop/refs/heads/main/files/pictures/Texhnolyze01.jpg";
      hash = "sha256-cTjyUMHIUMthaCgBITifu34b2+QavX8O8nV/kfuFC/A=";
    };
    base16Scheme = ../../files/config/stylix/schemes/base16/naitre-dark.yaml;
    opacity = {
      terminal = 0.95;
      popups = 1.0;
    };
    fonts.sizes = {
      terminal = fontSize;
      applications = fontSize;
      desktop = fontSize;
      popups = fontSize;
    };
  };

  gtk = {
    theme = {
      package = lib.mkForce pkgs.gruvbox-material-gtk-theme;
      name = lib.mkForce "Gruvbox-Material-Dark";
    };
    cursorTheme = cursor;
  };

  home.pointerCursor = cursor // {
    gtk.enable = true;
    x11.enable = true;
  };

  xresources.extraConfig = ''
    xterm*locale: true
    xterm*utf8: 2
    XTerm*VT100.Translations: #override \
          Shift Ctrl<Key>V: insert-selection(CLIPBOARD) \n\
          Shift Ctrl<Key>V: insert-selection(PRIMARY) \n\
          Shift<Btn1Down>: select-start() \n\
          Shift<Btn1Motion>: select-extend() \n\
          Shift<Btn1Up>: select-end(CLIPBOARD) \n\
  '';
}
