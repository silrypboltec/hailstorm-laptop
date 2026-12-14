{
  config,
  inputs,
  pkgs,
  ...
}:
let
  jona = inputs.jonabron.packages.${pkgs.stdenv.hostPlatform.system};
  audioPackages = with pkgs; [
    alsa-utils
    pulseaudioFull
    unstable.ffmpeg-full
    playerctl
    wireplumber
  ];
  shellPackages = with pkgs; [
    cached-nix-shell
    dialog
    chafa
    zellij
    tree
    eza
    bat
    zoxide
    jq
    fd
    rsync
    progress
    coreutils-full
  ];
  xorgPackages = with pkgs; [
    xorg.xrandr
    xorg.xprop
    xorg.xwininfo
    xorg.xkbutils
    xclip
    xdotool
    cliphist
    brightnessctl
  ];
  waylandPackages = with pkgs; [
    wtype
    wl-clipboard
    wlr-randr
    xwayland
    xwayland-satellite
    xdg-desktop-portal
    xdg-desktop-portal-gtk
    xdg-desktop-portal-wlr
  ];
  diskAndArchiverPackages = with pkgs; [
    zip
    p7zip
    unzip
    unrar
    hfsprogs
    ntfs3g
    cryptsetup
    testdisk
    encfs
    parted
    pciutils
    usbutils
  ];
  networkingPackages = with pkgs; [
    websocat
    openssl
  ];
in
{
  users.users.grok = {
    isNormalUser = true;
    shell = pkgs.bash;
    description = "grok";
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
      "plugdev"
      "guixbuild"
      "docker"
      "libvirtd"
      "bot"
      config.services.kubo.group
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFQ82oCxS/oLiF5Wor/ob5LuPi3e1BTwP84zZHdlCGS8 grokbot@box"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBhuavze3xppz+zchYJPjBNNc/Lq9bR5e2r4mbATWaSG iPhone 14"
    ];
    packages = with pkgs; [
      gum
      dragon-drop
      appimage-run
      unstable.claude-code
    ]
    ++ xorgPackages
    ++ waylandPackages
    ++ diskAndArchiverPackages
    ++ shellPackages
    ++ audioPackages
    ++ networkingPackages;
  };
}
