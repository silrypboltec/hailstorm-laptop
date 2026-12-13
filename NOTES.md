# hailstorm

```
flake.nix                  inputs + nixosConfigurations.hailstorm + homeConfigurations.puppy
hardware-configuration.nix generated, do not edit
modules/
  default.nix              flake-input NixOS modules + imports below
  packages.nix             overlay: pkgs.unstable + local packages from files/packages
  home-manager.nix         HM glue (users.puppy = modules/home)
  system/                  boot, hardware (udev, CUPS), nvidia, desktop (GDM, WMs), fonts,
                           locale, networking, audio, security, nix, environment (+xdg mime)
  services/                guix, flatpak, remote (ssh, tailscale), anonymity (tor/i2pd/ygg/kubo),
                           virtualisation
  programs/                shell (fish/zsh/bash, aliases.nix), tmux, apps (steam, thunar, ...)
  users/puppy.nix          user, groups, ssh keys, user packages (grouped)
  home/                    desktops, editors (nixmacs/nixvim), theme (stylix/gtk), programs, files
files/                     raw config, scripts, wallpapers, local package sources
  config/zsh, tmux, mango, kitty/extra.conf, nixvim/extra.lua, ...   (long inline strings)
```

Aliases: `rebuild` (system), `home-rebuild` (standalone HM).

## Parked snippets (removed from the active config)

Mullvad VPN (was in the networking section):

```nix
let
  mullvadSettings = pkgs.writeText "mullvad-settings.json" (builtins.toJSON {
    allow_lan = true;
    auto_connect = false;
    block_when_disconnected = false;
    settings_version = 10;
  });
in {
  services.mullvad-vpn = { enable = true; package = pkgs.mullvad-vpn; };
  systemd = {
    services.mullvad-daemon.environment.MULLVAD_SETTINGS_DIR = "/var/lib/mullvad-vpn";
    tmpfiles.settings."mullvad-settings"."/var/lib/mullvad-vpn/settings.json"."C+" = {
      user = "root"; group = "root"; mode = "0700"; argument = "${mullvadSettings}";
    };
  };
}
```

Networking extras:

```nix
networking.nameservers = [ "1.1.1.1" "8.8.8.8" ];
networking.firewall.allowedTCPPorts = [ 22 ];
systemd.network.wait-online.enable = false;               # faster boot
boot.initrd.systemd.network.wait-online.enable = false;
services.pipewire.jack.enable = true;                      # JACK apps
services.flatpak.update.onActivation = true;
```

Packages once listed but disabled: `unstable.gemini-cli-bin`, `ryujinx` (replaced by `ryubing`).
GTK icons: `gtk.iconTheme = { package = pkgs.gruvbox-dark-icons-gtk; name = "gruvbox-dark"; };`
Nvidia cursor fix: `environment.sessionVariables.WLR_NO_HARDWARE_CURSORS = "1";`

Alacritty palette (colors currently come from Stylix):

```nix
colors = {
  primary = { foreground = "#c5c8c6"; background = "#1d1f21"; };
  cursor = { text = "#1d1f21"; cursor = "#ffffff"; };
  normal = { black = "#1d1f21"; red = "#cc6666"; green = "#b5bd68"; yellow = "#e6c547";
             blue = "#81a2be"; magenta = "#b294bb"; cyan = "#70c0ba"; white = "#373b41"; };
  bright = { black = "#665c54"; red = "#ff3334"; green = "#9ec400"; yellow = "#f0c674";
             blue = "#81a2be"; magenta = "#b77ee0"; cyan = "#54ced6"; white = "#282a2e"; };
};
```
