{ pkgs, inputs, ... }:
{
  fonts.packages = with pkgs; [
    inputs.jonabron.packages.${stdenv.hostPlatform.system}.jonafonts.all
    inputs.jonabron.packages.${stdenv.hostPlatform.system}.google-sans-flex
    cartographCF
    gnutypewriter
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-emoji-blob-bin
    liberation_ttf
    fira-code
    fira-code-symbols
    dina-font
    proggyfonts
    uw-ttyp0
    terminus_font
    terminus_font_ttf
    tamzen
    powerline-fonts
    twitter-color-emoji
    iosevka
    nerd-fonts.symbols-only
    nerd-fonts.blex-mono
    maple-mono.truetype
    tt2020 # typewriter font
    emacs-all-the-icons-fonts # required for Emacs all-the-icons
    # unstable.google-fonts # Provides: Google Sans Flex
  ];
}
