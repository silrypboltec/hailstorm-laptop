{
  services = {
    tailscale = {
      enable = true;
    };
    openssh = {
      enable = true;
      openFirewall = false;
      ports = [ 22 ];
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
        MaxAuthTries = 1;
        AllowUsers = [
          "puppy"
          "grok"
        ];
        PerSourcePenalties = "crash:3600s authfail:3600s max:604800s";
      };
      extraConfig = ''
        Match User grok
          AuthorizedKeysFile /etc/ssh/authorized_keys.d/%u
      '';
    };
  };
}
