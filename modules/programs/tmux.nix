{ pkgs, ... }:
{
  programs.tmux = {
    enable = true;
    clock24 = true;
    plugins = [ pkgs.tmuxPlugins.gruvbox ];
    extraConfig = builtins.readFile ../../files/config/tmux/extra.conf;
  };
}
