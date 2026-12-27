# Links everything under ../../files into $HOME.
{ lib, pkgs, ... }:
let
  files = ../../files;
  wine = pkgs.wineWowPackages.full;

  # link "<target dir>" <source dir> [ names ]  ->  home.file entries
  link =
    target: dir: names:
    lib.genAttrs' names (n: lib.nameValuePair "${target}/${n}" { source = dir + "/${n}"; });
  # Same, for scripts that must be executable.
  exec =
    target: dir: names:
    lib.mapAttrs (_: v: v // { executable = true; }) (link target dir names);

  config = link ".config" (files + "/config");
  scripts = files + "/scripts";

  # Runs wine inside a dedicated prefix (created by wine*Setup.sh).
  wineRunner = prefix: {
    executable = true;
    text = ''
      #!/usr/bin/env bash

      export WINEPREFIX="$HOME/${prefix}"
      exec ${wine}/bin/wine "$@"
    '';
  };
in
{
  home.file =
    {
      # custom dynisland module (volume + brightness sliders), see files/config/dynisland/volume-module
      ".config/dynisland/modules/libvolume_module.so".source =
        "${
          pkgs.callPackage (files + "/config/dynisland/volume-module/default.nix") {
            dynisland = pkgs.unstable.dynisland;
          }
        }/lib/libexample_module.so";
    }
    // config [
      "dynisland/assets/default-cover.png"
      "dynisland/dynisland.ron"
      "dynisland/dynisland.scss"
      "dynisland/island.sh"
      "dynisland/scripts/cava-config"
      "dynisland/scripts/cava.sh"
      "dynisland/scripts/claude.sh"
      "dynisland/scripts/combined.sh"
      "dynisland/scripts/net.sh"
      "dynisland/scripts/record.sh"
      "dynisland/scripts/stats.sh"
      "dynisland/scripts/weather.sh"
      "dynisland/scripts/workspace.sh"
      "btop/btop.conf"
      "btop/themes/rumda.theme"
      "dunst/dunstrc"
      "fastfetch/config.jsonc"
      "hyprlock/hyprlock.conf"
      "hyprlock/hyprlock.png"
      "hyprlock/songdetail.sh"
      "hyprlock/vivek.jpg"
      "kitty/fuwamocoColorscheme.conf"
      "kitty/guixColorscheme.conf"
      "kitty/marnieColorscheme.conf"
      "kitty/monoColorscheme.conf"
      "mako/config"
      "nix-search-tv/config.json"
      "nix-search-tv/config.toml"
      "picom/picom.conf"
      "rofi/colors.rasi"
      "rofi/config.rasi"
      "rofi/fonts.rasi"
      "rofi/old/config.rasi"
      "rofi/old/squared-loji.rasi"
      "rofi/old/squared-nord.rasi"
      "television/cable/nix.toml"
      "waybar/config.jsonc"
      "waybar/guix.css"
      "waybar/layout.jsonc"
      "waybar/style.css"
      "wofi/config"
      "wofi/guixstyle.css"
      "wofi/redstyle.css"
      "wofi/style.css"
      "yazi/Gruvbox-Dark.tmTheme"
      "yazi/theme.toml"
      "zathura/zathurarc"
    ]
    # mpv: every script in files/config/mpv/scripts
    // config (
      map (n: "mpv/scripts/${n}") (builtins.attrNames (builtins.readDir (files + "/config/mpv/scripts")))
    )
    // config [ "mpv/fonts/fluent-system-icons.ttf" ]
    # Files whose target name differs (spaces) from the stored name
    // lib.mapAttrs' (to: from: lib.nameValuePair to { source = files + "/config/${from}"; }) {
      ".config/mpv/fonts/Netflix Sans Bold.otf" = "mpv/fonts/Netflix_Sans_Bold.otf";
      ".config/mpv/fonts/Netflix Sans Light.otf" = "mpv/fonts/Netflix_Sans_Light.otf";
      ".config/mpv/fonts/Netflix Sans Medium.otf" = "mpv/fonts/Netflix_Sans_Medium.otf";
      ".config/hyprlock/Fonts/JetBrains/JetBrains Mono Nerd.ttf" =
        "hyprlock/Fonts/JetBrains/JetBrains_Mono_Nerd.ttf";
      ".config/hyprlock/Fonts/SF Pro Display/SF Pro Display Bold.otf" =
        "hyprlock/Fonts/SF_Pro_Display/SF_Pro_Display_Bold.otf";
      ".config/hyprlock/Fonts/SF Pro Display/SF Pro Display Regular.otf" =
        "hyprlock/Fonts/SF_Pro_Display/SF_Pro_Display_Regular.otf";
    }
    # Vesktop themes
    // link ".config/vesktop/themes" (files + "/config/discord") [
      "dank.css"
      "guix.css"
      "fuwamoco-theme.css"
    ]
    # Wallpapers
    // link "Pictures/Wallpapers" (files + "/pictures") [
      "dangeroooous_jungle_wp.png"
      "marnieGruvbox.png"
      "demeLook.jpg"
      "helltakerStare.jpg"
      "lainGruvbox.jpg"
      "nixosAnime.png"
      "fuwamoco.jpg"
      "AsukaLangley01.png"
      "AsukaLangley02.png"
      "AsukaLangley03.jpg"
      "Evangelion01.jpg"
      "Texhnolyze01.jpg"
      "Texhnolyze02.jpg"
    ]
    # Emacs Functions
    // link ".nixmacs/config" (files + "/emacs") [
      "copy-region-to-wl-copy.el"
      "uniq-lines.el"
      "region-words-to-csv.el"
    ]
    # Shell functions, sourced by zsh (see files/config/zsh/shellInit.zsh)
    // link ".scripts/shell" scripts [
      "buildnix.sh"
      "cartom.sh"
      "crypt.sh"
      "disks.sh"
      "extract.sh"
      "fkill.sh"
      "generators.sh"
      "git-helper.sh"
      "guix-manager-helper.sh"
      "hashurl.sh"
      "mp4.sh"
      "nix-shell-prebuilds.sh"
      "upload.sh"
    ]
    # Standalone scripts
    // exec ".scripts" scripts [
      "flameshotCopyToClip.sh"
      "mango-exit.sh"
      "mvmg.sh"
      "naitreHUDBackup.sh"
      "polybar.sh"
      "record.sh"
      "toggleMute.sh"
      "viewScreenshot.sh"
      "waybar.sh"
      "wineOsuSetup.sh"
      "wineThirtytwoSetup.sh"
      "opac.sh"
      "vepape.sh"
      "imagePreviewInTheTerminal.sh"
      "askai.sh"
      "dmenu.sh"
      "screenrecord.sh"
      "recordme.sh"
      "unshell.sh"
      "naitreinfo.sh"
      "naitrewins.sh"
      "cord.sh"
      "privterm.sh"
      "shiftRightClick.sh"
      "hashdir.sh"
      "list-devices.sh"
      "naitreLayouts.sh"
      "pick.sh"
    ]
    // link ".scripts" scripts [
      "ncdu.nix"
      "screenkey.nix"
    ]
    // {
      ".wine-osu/runOsu.sh" = wineRunner ".wine-osu";
      ".wine-thirtytwo/runOsu.sh" = wineRunner ".wine-thirtytwo";
    };
}
