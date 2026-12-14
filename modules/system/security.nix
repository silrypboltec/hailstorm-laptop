{ lib, pkgs, ... }:
{
  security = {
    doas = {
      enable = true;
      wheelNeedsPassword = true;
      extraRules = [
        {
          groups = [ "wheel" ];
          noPass = false;
          keepEnv = true;
          persist = true;
        }
        {
          groups = [ "bot" ];
          noPass = true;
          keepEnv = true;
          persist = true;
        }
      ];
    };
    sudo = {
      extraRules = [
        {
          groups = [ "bot" ];
          commands = [
            command = "ALL";
            options = [ "NOPASSWD" ];
          ];
        }
      ];
    };
  };
  programs = {
    gnupg = {
      agent = {
        enable = true;
        enableSSHSupport = true;
      };
    };
    ssh = {
      askPassword = lib.mkForce "${pkgs.kdePackages.ksshaskpass}/bin/ksshaskpass";
    };
    firejail = {
      enable = true;
    };
  };
}
