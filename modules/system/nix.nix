{
  system = {
    stateVersion = "25.11";
  };
  nix = {
    settings = {
      auto-optimise-store = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };
  nixpkgs = {
    config = {
      allowUnfree = true;
      permittedInsecurePackages = [
        "librewolf-bin-146.0.1-1"
        "librewolf-bin-unwrapped-146.0.1-1"
      ];
    };
  };
  programs = {
    nix-ld = {
      enable = true; # run unpatched binaries
    };
  };
}
