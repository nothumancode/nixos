# Neovim: Geist (Vercel-style) theme, LSP, completion and format-on-save.
#
# Plugins, parsers and language tools all come from nixpkgs. There is no
# lazy.nvim or Mason: their runtime downloads don't work on NixOS or through
# Zscaler. Tools are appended to nvim's PATH, so a project's own versions
# (nix develop, direnv, node_modules) take precedence over these.
#
# The Lua config lives next to this file as plain Lua; edit it, then rebuild.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Nerd Font icons for files, the statusline and completion kinds. The
  # terminal needs a Nerd Font (e.g. "GeistMono Nerd Font Mono") or a Nerd
  # Font symbol fallback (Rex has one built in). Set false for plain ASCII.
  nerdFont = true;

  # nixd reads NixOS and Home Manager options from this flake.
  flake = "${config.home.homeDirectory}/nixos";
  host = "rodat";

  treesitter = pkgs.vimPlugins.nvim-treesitter.withPlugins (
    p: with p; [
      bash
      css
      diff
      dockerfile
      git_config
      git_rebase
      gitcommit
      gitignore
      html
      javascript
      jsdoc
      json
      lua
      luadoc
      make
      markdown
      markdown_inline
      nix
      python
      query
      regex
      rust
      toml
      tsx
      typescript
      vim
      vimdoc
      yaml
    ]
  );
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true; # EDITOR/VISUAL, used by git, gh and sudoedit
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    plugins = with pkgs.vimPlugins; [
      treesitter
      nvim-ts-autotag
      nvim-lspconfig
      SchemaStore-nvim
      blink-cmp
      friendly-snippets
      conform-nvim
      mini-nvim
      fzf-lua
      gitsigns-nvim
      which-key-nvim
      oil-nvim
    ];

    extraPackages = with pkgs; [
      # Nix
      nixd
      nixfmt
      # TypeScript/JavaScript; Prettier also formats JSON, YAML, Markdown, CSS
      vtsls
      vscode-langservers-extracted # eslint, jsonls
      yaml-language-server
      prettierd
      # Python
      basedpyright
      ruff
      # Rust
      rust-analyzer
      rustfmt
      # Shell
      bash-language-server
      shellcheck
      shfmt
      # TOML; Lua (for this config)
      taplo
      lua-language-server
      stylua
      # Picker
      fzf
      ripgrep
      fd
    ];

    initLua = lib.mkMerge [
      (lib.mkBefore ''
        -- Set by modules/home/neovim/default.nix
        vim.g.nerd_font = ${lib.boolToString nerdFont}
        vim.g.nix_flake = "${flake}"
        vim.g.nix_host = "${host}"
      '')
      (builtins.readFile ./init.lua)
    ];
  };

  xdg.configFile = {
    "nvim/lua/config".source = ./lua/config;
    "nvim/colors".source = ./colors;
  };

  home.sessionVariables.MANPAGER = "nvim +Man!";
}
