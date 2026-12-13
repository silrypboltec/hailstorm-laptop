{
  programs.virt-manager.enable = true;

  virtualisation = {
    libvirtd.enable = true;
    podman = {
      enable = true;
      defaultNetwork.settings.dns_enabled = true;
    };
    docker = {
      enable = true;
      daemon.settings.data-root = "/home/puppy/Documents/Docker/";
    };
  };
}
