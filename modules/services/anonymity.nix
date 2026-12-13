# Overlay networks. Only Tor is enabled, and it does not start at boot (`torstart` alias).
{ lib, ... }:
{
  services.tor = {
    enable = true;
    client.enable = true;
    torsocks.enable = true;
  };
  systemd.services.tor.wantedBy = lib.mkForce [ ];

  services.i2pd = {
    enable = false;
    address = "127.0.0.1";
    proto = {
      # Firefox: SOCKS5 127.0.0.1:4447, leave HTTP and HTTPS proxies blank.
      http.enable = true;
      socksProxy.enable = true;
      httpProxy.enable = true;
      sam.enable = true;
    };
  };

  services.yggdrasil = {
    enable = false;
    persistentKeys = false;
    settings.Peers = [
      "tls://n.ygg.yt:443"
      "tls://b.ygg.yt:443"
      "tcp://s-fra-0.sergeysedoy97.ru:65533"
      "tcp://yggdrasil.su:62486"
      "tls://yggdrasil.su:62586"
      "tls://helium.avevad.com:1337"
      "tcp://ygg.mkg20001.io:80"
      "tcp://bode.theender.net:42069"
    ];
  };

  # Private IPFS node, API on loopback + Tailscale only.
  services.kubo = {
    enable = false;
    settings = {
      Bootstrap = [ ];
      Routing.Type = "none";
      Discovery.MDNS.Enabled = false;
      Swarm.DisableNatPortMap = true;
      Addresses = {
        Swarm = [ ];
        API = [
          "/ip4/127.0.0.1/tcp/7766"
          "/ip4/100.92.15.5/tcp/7766"
        ];
        Gateway = [ ];
      };
      API.HTTPHeaders = {
        Access-Control-Allow-Origin = [
          "http://100.92.15.5:7766"
          "http://127.0.0.1:7766"
        ];
        Access-Control-Allow-Methods = [
          "PUT"
          "POST"
        ];
      };
    };
  };
}
