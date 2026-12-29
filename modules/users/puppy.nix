{
  config,
  inputs,
  pkgs,
  ...
}:
let
  pythonWrapped = pkgs.python313.withPackages (
    ps: with ps; [
      utils
      requests
      urllib3
      setuptools
      pip
      json5
      flask
    ]
  );
  agsPackage = inputs.ags.packages.${pkgs.stdenv.hostPlatform.system}.default;
  bundleDesktopApplications = with pkgs; [
    mullvad
    keepassxc
    qbittorrent
    discord
    unstable.whatsapp-electron
    libreoffice
    unstable.markless
    zathura
    texliveFull
    localsend
    unstable.librepods
    gnome-shell-extensions
    xfce.thunar
    xfce.tumbler
    gnome-font-viewer
    fontforge-gtk
    fontpreview
  ];
  bundleFetchers = with pkgs; [
    hyfetch
    pridefetch
    fastfetch
    pfetch
    microfetch
    onefetch
  ];
  bundleDevelopment = with pkgs; [
    unstable.electron
    unstable.bun
    unstable.nodejs
    unstable.eask-cli
    pnpm
    glib
    uv
    zig
    go
    gopls
    nil
    nixfmt
    nix-prefetch-scripts
    gh
    unstable.tgpt
    unstable.claude-code
    unstable.llama-cpp
    unstable.code-cursor
    unstable.vscode.fhs
    unstable.vscodium.fhs
  ];
  bundleVMsAndContainers = with pkgs; [
    dive
    podman-tui
    docker-compose
    qemu
    qemu_kvm
    firejail
    unstable.bubblewrap
  ];
  bundleKDE = with pkgs.kdePackages; [
    kcalc
    kcharselect
    kclock
    kcolorchooser
    kolourpaint
    isoimagewriter
    partitionmanager
    ksystemlog
  ];
  bundleMedia = with pkgs; [
    cmus
    kew
    picard
    kdePackages.kdenlive
    obs-studio
    gpu-screen-recorder
    gpu-screen-recorder-gtk
    unstable.ffmpeg-full
    unstable.yt-dlp
    imagemagick
    feh
    gimp3-with-plugins
    krita
    pamixer
    alsa-utils
    pulseaudioFull
    pavucontrol
   ];
  bundleDesktop = with pkgs; [
    mpvpaper
    unstable.dux-files
    unstable.dux-search
    unstable.dux-calendar
    unstable.dux-gop
    unstable.quickshell
    waybar
    swaybg
    swayidle
    sway-audio-idle-inhibit
    hyprlock
    swaylock-fancy
    wlsunset
    gammastep
    redshift
    wofi
    rofi
    rofimoji
    fuzzel
    sherlock-launcher
    # mako
    foot
    marker
    gradia
    wayscriber
    wtype
    wl-clipboard
    cliphist
    wlr-randr
    unstable.ydotool
    brightnessctl
    playerctl
    unstable.mousepad
    wireplumber
    grim
    slurp
    grimblast
    sway-contrib.grimshot
    hyprshot
    unstable.hyprpicker
    unstable.wl-kbptr
    unstable.dmenu-wayland
    flameshot
    wf-recorder
    unstable.dynisland
    unstable.cava
    (writeShellScriptBin "island" ''
      exec "$HOME/.config/dynisland/island.sh" "$@"
    '')
    xwayland
    xwayland-satellite
    # xdg-desktop-portal
    # xdg-desktop-portal-gtk
    # xdg-desktop-portal-wlr
    xclip
    xdotool
    xorg.xrandr
    xorg.xprop
    xorg.xwininfo
    xorg.xkbutils
  ];
  bundleGames = with pkgs; [
    gamescope
    wineWowPackages.full
    winetricks
    kdePackages.kpat
    prismlauncher
  ];
  bundleJonabron = with inputs.jonabron.packages.${pkgs.stdenv.hostPlatform.system}; [
    inputs.akuma.packages.${pkgs.stdenv.hostPlatform.system}.default
    grok-bot
    sovbus
    wallhaven-carousel
    urbit
    lookinglass
    walletinfo
    urbit-sigil
    bmical
    eromedownloader
    shijima
    airpods-aggregator
  ];
  bundleEmulators = with pkgs; [
    azahar
    ryubing
    skyemu
  ];
  bundleBrowsers = with pkgs; [
    unstable.brave
    microsoft-edge
    librewolf-bin
    tor-browser
  ];
  bundleSecurity = with pkgs; [
    metasploit
    wpscan
    hashcat
    sqlmap
    zenmap
  ];
  bundleArcan = with pkgs.unstable; [
    pipeworld
    pipeworld-wrapped
    arcan
    arcan-all-wrapped
    xarcan
    cat9
    cat9-wrapped
  ];
  bundleHaskell = with pkgs; [
    # haskell.compiler.native-bignum.ghc98
    haskellPackages.cabal-install
    cabal2nix
    stack
    xmobar
  ];
  bundleArchiving = with pkgs; [
    zip
    p7zip
    unzip
    unrar
    appimage-run
    rsync
    yazi
    gparted
    parted
    hfsprogs
    ntfs3g
    cryptsetup
    testdisk
    encfs
    veracrypt
  ];
  bundleRust = with pkgs; [
    cargo
    rustc
    rustfmt
    clippy
    rust-analyzer
    libgcc
    rustlings
  ];
  bundleShellUtilities = with pkgs; [
    zellij
    tree
    gum
    dialog
    chafa
    dragon-drop
    cached-nix-shell
    unstable.powershell
    charm-freeze
    translate-shell
    progress
    jq
    fd
    pciutils
    usbutils
    websocat
    openssl
    coreutils-full
    sops
    age
    eza
    bat
    zoxide
    bottom
    bandwhich
  ];
in
{
  users.users.puppy = {
    isNormalUser = true;
    shell = pkgs.fish;
    description = "puppy";
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
      "plugdev"
      "guixbuild"
      "docker"
      "ydotool"
      "libvirtd"
      "ollama"
    ]
    ++ (pkgs.lib.optional config.services.kubo.enable config.services.kubo.group);
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFQ82oCxS/oLiF5Wor/ob5LuPi3e1BTwP84zZHdlCGS8 grokbot@box"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBhuavze3xppz+zchYJPjBNNc/Lq9bR5e2r4mbATWaSG iPhone 14"
    ];
    packages = with pkgs; [
      pythonWrapped
      agsPackage
      (pkgs.pass.withExtensions (exts: with exts; [ pass-import ]))
    ]
    ++ bundleDesktopApplications
    ++ bundleArcan
    ++ bundleVMsAndContainers
    ++ bundleArchiving
    ++ bundleKDE
    ++ bundleHaskell
    ++ bundleBrowsers
    ++ bundleGames
    ++ bundleMedia
    ++ bundleDesktop
    ++ bundleShellUtilities
    ++ bundleDevelopment
    ++ bundleFetchers
    ++ bundleJonabron;
  };
}
