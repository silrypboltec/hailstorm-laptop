{
  config,
  inputs,
  pkgs,
  ...
}:
let
  jona = inputs.jonabron.packages.${pkgs.stdenv.hostPlatform.system};
  pythonWrapped = pkgs.python313.withPackages (
    ps: with ps; [
      utils
      requests
      urllib3
      setuptools
      pip
    ]
  );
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
      "libvirtd"
      config.services.kubo.group
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFQ82oCxS/oLiF5Wor/ob5LuPi3e1BTwP84zZHdlCGS8 grokbot@box"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBhuavze3xppz+zchYJPjBNNc/Lq9bR5e2r4mbATWaSG iPhone 14"
    ];

    packages = [
      inputs.ags.packages.${pkgs.stdenv.hostPlatform.system}.default
      jona.grok-bot
      jona.sovbus
      jona.urbit
      jona.lookinglass
      jona.walletinfo
      jona.urbit-sigil
      jona.akuma
      jona.bmical
      jona.eromedownloader
      jona.shijima
      pythonWrapped
      (pkgs.pass.withExtensions (exts: with exts; [ pass-import ]))
    ]
    ++ (with pkgs; [
      # --- Shell & CLI utilities ---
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
      pamixer
      alsa-utils
      pulseaudioFull
      pavucontrol
      sops
      age
      # Alternative programs
      eza
      bat
      zoxide
      bottom
      bandwhich
      btop
      ripgrep
      ripgrep-all
      clock-rs
      pokeget-rs
      # Fetch tools
      hyfetch
      pridefetch
      fastfetch
      pfetch
      microfetch
      onefetch
      blahaj

      # --- Archives, files, disks ---
      zip
      p7zip
      unzip
      unrar
      appimage-run
      rsync
      yazi
      gparted
      parted
      hfsprogs # Apple HFS+
      ntfs3g # NTFS
      cryptsetup # LUKS
      testdisk # file recovery
      encfs # encrypted folders
      veracrypt
      keepassxc

      # --- Dev: general ---
      unstable.electron
      unstable.bun
      unstable.nodejs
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
      grok-cli-custom
      tgpt
      unstable.claude-code
      unstable.code-cursor
      opencode
      edwood
      arduino-ide
      # Haskell
      haskell.compiler.native-bignum.ghc98
      haskellPackages.cabal-install
      cabal2nix
      stack
      xmobar # XMonad
      # Rust
      cargo
      rustc
      rustfmt
      clippy
      rust-analyzer
      libgcc
      rustlings
      # Containers & VMs
      dive
      podman-tui
      docker-compose
      qemu
      qemu_kvm
      firejail
      bubblewrap

      # --- Security / pentest ---
      metasploit
      wpscan
      hashcat
      sqlmap
      zenmap

      # --- Desktop apps ---
      unstable.brave
      unstable.librepods
      microsoft-edge
      librewolf-bin # for I2P
      localsend
      tor-browser # for Tor
      mullvad
      qbittorrent
      discord
      vesktop
      element-desktop
      signal-desktop-bin
      telegram-desktop
      libreoffice
      zathura
      texliveFull
      gnome-shell-extensions
      xfce.thunar
      kdePackages.dolphin
      xfce.tumbler
      gnome-font-viewer
      fontforge-gtk
      fontpreview
      kdePackages.kcalc
      kdePackages.kcharselect
      kdePackages.kclock
      kdePackages.kcolorchooser
      kdePackages.kolourpaint
      kdePackages.isoimagewriter
      kdePackages.partitionmanager
      kdePackages.ksystemlog
      kdePackages.qt5compat

      # --- Media ---
      spotify
      cmus
      kew # terminal music player with cover preview
      strawberry
      picard # mp3 tagging
      ardour
      kdePackages.kdenlive
      obs-studio
      gpu-screen-recorder
      unstable.ffmpeg-full
      unstable.yt-dlp
      imagemagick
      imv
      feh
      gimp3-with-plugins
      krita
      mpvpaper

      # --- Wayland / X11 desktop tooling ---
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
      mako
      foot
      marker
      gradia
      wayscriber
      wtype
      wl-clipboard
      cliphist
      wlr-randr
      brightnessctl
      playerctl
      wireplumber
      grim
      slurp
      grimblast
      sway-contrib.grimshot
      hyprshot
      hyprpicker
      flameshot
      wf-recorder
      xwayland
      xwayland-satellite
      xdg-desktop-portal
      xdg-desktop-portal-gtk
      xdg-desktop-portal-wlr
      xclip
      xdotool
      xorg.xrandr
      xorg.xprop
      xorg.xwininfo
      xorg.xkbutils

      # --- Games & Wine ---
      gamescope
      wineWowPackages.full
      winetricks
      ace-of-penguins
      kdePackages.kpat
      azahar # 3DS emulator
      ryubing # Switch emulator (ryujinx fork)
      skyemu # Game Boy Advance emulator
      prismlauncher # Minecraft

      # --- Arcan ---
      pipeworld
      pipeworld-wrapped
      arcan
      arcan-all-wrapped
      xarcan
      cat9
      cat9-wrapped
    ]);
  };
}
