{ lib, pkgs, ... }:
{
  /*
  sops = {
    defaultSopsFile = ../../files/secrets/secrets.yaml;
    age.sshKeyPaths = [
      "/etc/ssh/ssh_host_ed25519_key"
    ];
    secrets = {
      wifi_hidden_ssid = {};
      wifi_home_ssid = {};
      wifi_phone_ssid = {};
      wifi_hidden_psk = {};
      wifi_home_psk = {};
      wifi_phone_psk = {};
    };
    templates."wpa_supplicant.conf" = {
      owner = "root";
      mode = "0600";
      content = ''
        ctrl_interface=/run/wpa_supplicant
        ctrl_interface_group=wheel
        update_config=1

        network={
          ssid="${config.sops.placeholder.wifi_hidden_ssid}";
          psk="${config.sops.placeholder.wifi_hidden_psk}"
          key_mgmt=WPA-PSK
          proto=WPA2
          priority=0
        }

        network={
          ssid="${config.sops.placeholder.wifi_home_ssid}";
          psk="${config.sops.placeholder.wifi_home_psk}"
          key_mgmt=WPA-PSK
          proto=WPA2
          priority=1
        }

        network={
          ssid="${config.sops.placeholder.wifi_phone_ssid}";
          psk="${config.sops.placeholder.wifi_phone_psk}"
          key_mgmt=WPA-PSK
          proto=WPA2
          priority=2
        }
      '';
    };
  };
  */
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
        {
          users = [ "puppy" ];
          runAs = "grok";
          noPass = true;
        }
      ];
    };
    sudo = {
      extraRules = [
        {
          groups = [ "bot" ];
          commands = [
            {
              command = "ALL";
              options = [ "NOPASSWD" ];
            }
          ];
        }
        {
          users = [ "puppy" ];
          runAs = "grok";
          commands = [
            {
              command = "ALL";
              options = [ "NOPASSWD" ];
            }
          ];
        }
      ];
    };
  };
  # Lets root (doas/rebuild) use the puppy-owned repo without "dubious ownership" errors.
  programs.git = {
    enable = true;
    config.safe.directory = "/etc/nixos";
  };
  programs = {
    gnupg = {
      agent = {
        enable = true;
        enableSSHSupport = true;
      };
    };
    ssh = {
      knownHosts = {
        "grokbot@box" = {
          publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFQ82oCxS/oLiF5Wor/ob5LuPi3e1BTwP84zZHdlCGS8";
        };
        "iPhone 14" = {
          publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBhuavze3xppz+zchYJPjBNNc/Lq9bR5e2r4mbATWaSG";
        };
      };
    };
    firejail = {
      enable = true;
    };
  };
}
