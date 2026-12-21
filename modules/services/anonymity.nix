# Overlay networks. Only Tor is enabled, and it does not start at boot (`torstart` alias).
{ pkgs, inputs, lib, ... }:
let
  originalPeers = [
    "tls://n.ygg.yt:443"
    "tls://b.ygg.yt:443"
    "tcp://s-fra-0.sergeysedoy97.ru:65533"
    "tcp://yggdrasil.su:62486"
    "tls://yggdrasil.su:62586"
    "tls://helium.avevad.com:1337"
    "tcp://ygg.mkg20001.io:80"
    "tcp://bode.theender.net:42069"
  ];
  extraPeers = [
    "tls://ygg.mkg20001.io:443"
    "tcp://ygg.mkg20001.io:80"
    "tcp://ygg1.mk16.de:1337?key=0000000087ee9949eeab56bd430ee8f324cad55abf3993ed9b9be63ce693e18a"
    "tls://ygg1.mk16.de:1338?key=0000000087ee9949eeab56bd430ee8f324cad55abf3993ed9b9be63ce693e18a"
    "tcp://ygg2.mk16.de:1337?key=000000d80a2d7b3126ea65c8c08fc751088c491a5cdd47eff11c86fa1e4644ae"
    "tls://ygg2.mk16.de:1338?key=000000d80a2d7b3126ea65c8c08fc751088c491a5cdd47eff11c86fa1e4644ae"
    "tls://159.195.4.143:9001"
    "tls://vpn.ltha.de:443?key=0000006149970f245e6cec43664bce203f2514b60a153e194f31e2b229a1339d"
    "tcp://yggdrasil.su:62486"
    "tls://yggdrasil.su:62586"
    "tcp://94.159.110.4:65535"
    "tcp://[2a0b:4142:ce0::2]:65535"
    "tcp://94.159.111.184:65535"
    "tcp://[2a0b:4142:e9e::2]:65535"
    "tcp://87.251.77.39:65535"
    "tcp://31.57.241.104:65535"
    "tcp://[2a0c:b641:ce0::25d8:c5d6]:65535"
    "tcp://ip4.fvm.mywire.org:8080?key=000000000143db657d1d6f80b5066dd109a4cb31f7dc6cb5d56050fffb014217"
    "tcp://ip6.fvm.mywire.org:8080?key=000000000143db657d1d6f80b5066dd109a4cb31f7dc6cb5d56050fffb014217"
    "tls://helium.avevad.com:1337"
    "tls://103.109.234.106:443?key=000000035621c71b5610434589df051aed2688510f904ae79860668dc0fbf182"
    "tls://[2a0f:b240:e:162::1]:443?key=000000035621c71b5610434589df051aed2688510f904ae79860668dc0fbf182"
    "tls://ygg-oracle.axxa.dev:18080"
    "tls://64.226.122.118:10000"
    "tls://yggdrasil.neilalexander.dev:64648?key=ecbbcb3298e7d3b4196103333c3e839cfe47a6ca47602b94a6d596683f6bb358"
    "tcp://bode.theender.net:42069"
    "tls://bode.theender.net:42169?key=f91b909f43829f8b20732b3bcf80cbc4bb078dd47b41638379a078e35984c9a4"
    "tls://n.ygg.yt:443"
    "tls://b.ygg.yt:443"
    "tls://g.ygg.yt:443"
    "tls://des.8px.sk:4321"
    "tls://reticulum.me:12393?key=a3d411280dfc350a4484aa3da5feb0407518c5820cbb011d5620347769b26665"
    "tcp://de.wwire.su:2230"
    "tls://de.wwire.su:2231"
    "tls://sb.eldritcht.fun:47736"
    "tcp://sb.eldritcht.fun:47737"
    "tls://62.83.97.198:9443?key=c706b8ea6abbcaf935b32df2b1a8783564877389619f9d4322ad6edde86c6548"
  ];
in
{
  services.tor = {
    enable = true;
    client = {
      enable = true;
      transparentProxy = {
        enable = true;
      };
      dns = {
        enable = true;
      };
    };
    torsocks = {
      enable = true;
    };
    settings = {
      HardwareAccel = 1;
      AvoidDiskWrites = 1;
      NumCPUs = 4;
      CircuitBuildTimeout = 10;
      LearnCircuitBuildTimeout = 0;
      ExitNodes = "{ad},{al},{at},{ba},{be},{bg},{by},{ch},{cy},{cz},{de},{dk},{ee},{es},{fi},{fo},{fr},{gb},{gg},{gi},{gr},{hr},{hu},{ie},{im},{is},{it},{je},{li},{lt},{lu},{lv},{mc},{md},{me},{mk},{mt},{nl},{no},{pl},{pt},{ro},{rs},{ru},{se},{si},{sk},{sm},{ua},{va},{xk},{ca},{mx},{us}";
      StrictNodes = 1;
    };
  };
  # systemd.services.tor.wantedBy = lib.mkForce [ ];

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
    enable = true;
    persistentKeys = false;
    settings.Peers = lib.unique (originalPeers ++ extraPeers);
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
  services.mullvad-vpn = {
    enable = false;
    package = pkgs.unstable.mullvad;
    gui = {
      enable = true;
      package = pkgs.unstable.mullvad-vpn;
    };
  };
}
