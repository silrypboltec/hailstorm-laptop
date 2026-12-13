{ pkgs, ... }:
{
  nixMacs = {
    enable = true;
    themes = {
      filian = true; # active theme
      installAll = true;
      fuwamoco = false;
      marnie = false;
      gruvbox = false;
      templeos = false;
      guix = false;
      plan9 = false;
      acme = false;
      jungle = false;
      cappuccinoNoir = false;
      jungleVibrant = false;
    };
    exwm = {
      enable = true;
      layout = "qwerty";
    };
    wayland = {
      enable = true;
      separatePackage = true;
    };
  };

  programs.nixvim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    globals.mapleader = " ";
    luaLoader.enable = true;
    # Emacs-style and tab/split keymaps
    extraConfigLua = builtins.readFile ../../files/config/nixvim/extra.lua;

    plugins = {
      lualine.enable = true;
      telescope.enable = true;
      nvim-autopairs.enable = true;
      which-key.enable = true;
      web-devicons.enable = true;
      rainbow-delimiters.enable = true;
      colorizer.enable = true; # hex color preview
      visual-multi.enable = true;
      markdown-preview.enable = true;
      # LSP
      cmp.enable = true;
      lsp.enable = true;
      rustaceanvim.enable = true;
      treesitter = {
        enable = true;
        settings = {
          highlight.enable = true;
          indent.enable = true;
        };
        grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
          rust
          nix
          haskell
          markdown
          c
          lua
          html
          css
          json
          javascript
        ];
      };
      treesitter-textobjects.enable = true;
      treesitter-context.enable = true;
    };

    keymaps = [
      {
        key = "<leader>ff";
        action = "require('felescope.builfin').find_files";
        mode = "n";
      }
      {
        key = "<leader>ss";
        action = ":Telescope live_grep<CR>";
        mode = "n";
      }
      {
        key = "<leader>bb";
        action = ":Telescope buffers<CR>";
        mode = "n";
      }
      {
        key = "<leader>o";
        action = "<C-w>w";
        mode = "n";
      }
    ];

    opts = {
      number = true;
      relativenumber = true;
      # Tabs
      tabstop = 2;
      softtabstop = 2;
      shiftwidth = 2; # spaces per (auto)indent step
      showtabline = 2;
      expandtab = true;
      smartindent = true;
      breakindent = true;
      linebreak = true; # wrap long lines at a character
      cursorline = true;
      scrolloff = 8; # lines kept above/below the cursor
      mouse = "a";
      foldmethod = "manual";
      foldenable = false;
      swapfile = false;
      spell = false;
      timeoutlen = 300; # mapped-sequence timeout
      termguicolors = true; # 24-bit RGB
      showmode = true;
      cmdheight = 0; # hide cmdline unless needed
      # Splits
      splitbelow = true;
      splitright = true;
      splitkeep = "screen";
      fillchars.eob = " "; # hide end-of-buffer tildes
    };
  };
}
