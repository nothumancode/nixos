# Neovim: Geist (Vercel-style) theme, LSP, completion and format-on-save.
#
# Plugins, parsers and language tools all come from nixpkgs. There is no
# lazy.nvim or Mason: their runtime downloads don't work on NixOS or through
# Zscaler. Tools are appended to nvim's PATH, so a project's own versions
# (nix develop, direnv, node_modules) take precedence over these.
#
# The Lua config lives next to this file as plain Lua; edit it, then rebuild.
#
# Size: the editor with its plugins and parsers is about 65 MB; the language
# tools are most of the rest. Any editor needs the same tools, so switching
# editors doesn't help: Helix is 30 MB plus 184 MB of grammars, and its
# keys aren't Vim's. Mind a new tool's closure (`nix path-info -Sh`): vtsls
# was replaced because it brought 250 MB, a second Node.js among it.
#
# Also a package, `nix run .#neovim`, below.
{ config, ... }:
let
  module = config.flake.modules.homeManager.neovim;
in
{
  # Neovim with this config, without Home Manager or an install:
  # `nix run .#neovim -- <args>` here, `nix run github:nothumancode/nixos#neovim`
  # anywhere. The config comes from the Nix store (-u, and first on
  # 'runtimepath'), and ~/.config/nvim, if there is one, is left out. Data and
  # state (undo, shada, logs) are Neovim's usual ones.
  perSystem =
    { homeConfig, pkgs, ... }:
    let
      hm = homeConfig [ module ];
      configDir = "${hm.home-files}/.config/nvim";
      isolate = ''
        lua local c = vim.fn.stdpath("config")
        vim.opt.rtp:remove({ c, c .. "/after" })
        vim.opt.rtp:prepend("${configDir}")
      '';
    in
    {
      packages.neovim = pkgs.writeShellApplication {
        name = "nvim";
        text = ''
          exec ${hm.programs.neovim.finalPackage}/bin/nvim \
            --cmd ${pkgs.lib.escapeShellArg isolate} -u ${configDir}/init.lua "$@"
        '';
      };
    };

  flake.modules.homeManager.neovim =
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

      # nixd reads system and Home Manager options from this flake: the
      # checkout in ~/nixos, found when Neovim starts (lua/config/lsp.lua).
      # NixOS's on Linux, nix-darwin's on the Macs.
      nixSystem =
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
          defaultEditor = true; # EDITOR/VISUAL, used by git, gh and sudoedit
          viAlias = true;
          vimAlias = true;
          vimdiffAlias = true;

          # Don't bundle wl-clipboard: with its xdg-utils, Perl, GLib and systemd
          # it's 200 MB on a machine without them, and nothing here uses it. WSL
          # goes through clip.exe (lua/config/clipboard.lua), macOS has pbcopy,
          # and elsewhere Neovim falls back to tmux or OSC 52, or to a wl-copy the
          # desktop puts on PATH.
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

          # Tools for the languages in use: Python, TypeScript/JavaScript, Nix and
          # Bash, plus Lua and TOML for this config. No Rust: rustfmt alone brings
          # rustc and LLVM, 1.9 GB; a Rust project's dev shell provides them.
          extraPackages =
            with pkgs;
            lib.optionals config.programs.neovim.languageTools [
              # Nix
              nixd
              nixfmt
              # TypeScript/JavaScript; Prettier also formats JSON, YAML, Markdown, CSS.
              # typescript-language-server runs tsserver as vtsls did, refactorings
              # included, on the Node.js the other servers share: 24 MB against
              # vtsls's 250. (TypeScript 7's `tsc --lsp` has no refactorings yet.)
              typescript-language-server
              vscode-langservers-extracted # eslint, jsonls
              yaml-language-server
              prettierd
              # Python. Give uv a Nix-native fallback for PEP 723 scripts.
              uv
              python3
              basedpyright
              ruff
              # Shell
              bash-language-server
              shellcheck
              shfmt
              # TOML; Lua (for this config)
              taplo
              lua-language-server
              stylua
            ]
            ++ [
              # Picker
              fzf
              ripgrep
              fd
            ];

          initLua = lib.mkMerge [
            (lib.mkBefore ''
              -- Set by modules/home/neovim/default.nix
              vim.g.nerd_font = ${lib.boolToString nerdFont}
              vim.g.nix_flake = vim.fs.joinpath(vim.env.HOME, "nixos")
              vim.g.nix_system = "${nixSystem}"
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
    };
}
