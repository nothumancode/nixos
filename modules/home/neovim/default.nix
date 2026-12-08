{
  config,
  lib,
  pkgs,
  ...
}:
let
  nerdFont = true;

  nixdOptionsFrom =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "darwinConfigurations.studio"
    else
      "nixosConfigurations.rodat";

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
  options.programs.neovim.languageTools = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Language servers and formatters on Neovim's PATH (about 300 MB). Sandbox
      images leave them out to start sooner; agents there use the project's
      own tools.
    '';
  };

  config = {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      vimdiffAlias = true;

      waylandSupport = false;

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

      extraPackages =
        with pkgs;
        lib.optionals config.programs.neovim.languageTools [
          nixd
          nixfmt
          typescript-language-server
          vscode-langservers-extracted
          yaml-language-server
          prettierd
          uv
          python3
          basedpyright
          ruff
          bash-language-server
          shellcheck
          shfmt
          taplo
          lua-language-server
          stylua
        ]
        ++ [
          fzf
          ripgrep
          fd
        ];

      initLua = lib.mkMerge [
        (lib.mkBefore ''
          -- Set by modules/home/neovim/default.nix
          vim.g.nerd_font = ${lib.boolToString nerdFont}
          vim.g.nix_flake = vim.fs.joinpath(vim.env.HOME, "nixos")
          vim.g.nix_system = "${nixdOptionsFrom}"
        '')
        (builtins.readFile ./init.lua)
      ];
    };

    xdg.configFile = {
      "nvim/lua/config".source = ./lua/config;
      "nvim/colors".source = ./colors;
    };

    home.sessionVariables.MANPAGER = "nvim +Man!";
  };
}
