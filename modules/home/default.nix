# Home-Manager config for puppy. Raw config files live in ../../files and are linked by ./files.nix.
{
  imports = [
    ./desktops.nix
    ./editors.nix
    ./theme.nix
    ./programs.nix
    ./files.nix
  ];

  home = {
    username = "puppy";
    homeDirectory = "/home/puppy";
    stateVersion = "25.05";
    sessionVariables.XDG_DATA_DIRS = "$HOME/.guix-profile/share:$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share:$XDG_DATA_DIRS";
  };
}
