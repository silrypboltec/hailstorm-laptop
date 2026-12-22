# Login shell is fish; zsh (Oh-My-Zsh) is the main interactive config; bash is minimal.
# Shell snippets live in files/config/zsh/, aliases in ./aliases.nix.
{
  programs = {
    fish = {
      enable = true;
      vendor = {
        completions = {
          enable = true;
        };
      };
      generateCompletions = true;
    };
    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
      ohMyZsh = {
        enable = true;
        theme = "";
      };
      shellAliases = import ./aliases.nix;
      shellInit = builtins.readFile ../../files/config/zsh/shellInit.zsh;
      promptInit = builtins.readFile ../../files/config/zsh/promptInit.zsh;
    };
    bash = {
      completion.enable = true;
      enableLsColors = true;
      promptInit = ''
        PS1="\h:\w \u\$ "
      '';
      shellInit = "eval \"$(direnv hook bash)\"";
      shellAliases = {
        q = "exit";
        l = "ls $@";
        la = "ls -r -A $@";
        garbage = "sudo nix-collect-garbage -d $@";
        rebuild = "sudo nixos-rebuild switch $@";
        hf = "hyfetch $@";
        e = "nixmacs -nw $@";
        size = "du -sh $@";
        mf = "microfetch $@";
        wp = "feh --bg-fill $@";
      };
    };
  };
}
