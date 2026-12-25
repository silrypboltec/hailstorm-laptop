{ config, pkgs, lib, inputs, ... }:
{
  systemd.tmpfiles.rules = [
    "d /mnt 0775 puppy users -"
    "d /mnt/windows/Users/glenda/ollama 0775 puppy users -"
    "d /mnt/windows/Users/glenda/ollama/models 0755 puppy users -"
  ];
  fileSystems."/mnt/windows" = {
    device = "/dev/disk/by-label/FRONT";
    fsType = "ntfs3";
    options = [
      "rw"
      "nofail"
      "x-systemd.device-timeout=5s"
      "uid=0"
      "gid=0"
      "umask=000"
    ];
  };
}
