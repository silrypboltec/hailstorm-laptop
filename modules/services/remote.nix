# Remote access: Tailscale + SSH (key-only, firewall closed; reachable via tailscale0).
{
  services.tailscale.enable = true;

  services.openssh = {
    enable = true;
    openFirewall = false;
    ports = [ 22 ];
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
      MaxAuthTries = 1;
      AllowUsers = [ "puppy" ];
      PerSourcePenalties = "crash:3600s authfail:3600s max:604800s";
    };
  };
}
