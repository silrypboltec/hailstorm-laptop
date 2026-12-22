{ inputs, pkgs, ... }:
{
  programs = {
    ydotool = {
      enable = true;
    };
    direnv = {
      enable = true;
      package = pkgs.unstable.direnv;
      loadInNixShell = true;
      nix-direnv = {
        enable = true;
        package = pkgs.unstable.nix-direnv;
      };
    };
    firefox.enable = true;
    git.enable = true;
    less.enable = true;
    fzf.fuzzyCompletion = true;

    thunar = {
      enable = true;
      plugins = with pkgs.xfce; [
        thunar-media-tags-plugin
        thunar-archive-plugin
      ];
    };

    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    spicetify = {
      enable = true;
      theme = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system}.themes.nightlight;
    };

    # dux-files = {
    #   enable = true;
    #   package = pkgs.unstable.dux-files;
    #   portal = {
    #     enable = true;
    #   };
    #   systemd = {
    #     enable = true;
    #   };
    # };
    dux-shell = {
      enable = true;
      systemd = {
        enable = true;
      };
      package = pkgs.unstable.dux-shell;
      quickshell = {
        package = pkgs.unstable.quickshell;
      };
    };
  };
}
