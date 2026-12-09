{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.micro;

  toolsFoundOnPath = [
    pkgs.nixfmt
    pkgs.ruff
    pkgs.shfmt
    pkgs.shellcheck
  ];

  microWithTools = pkgs.symlinkJoin {
    name = "micro-with-tools-${pkgs.micro.version}";
    paths = [ pkgs.micro ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/micro --suffix PATH : ${lib.makeBinPath toolsFoundOnPath}
    '';
    meta.mainProgram = "micro";
  };

  microFormat = pkgs.writeShellApplication {
    name = "micro-format";
    text = builtins.readFile ./micro-format.sh;
  };

  autofmt = pkgs.replaceVars ./autofmt.lua {
    microFormat = lib.getExe microFormat;
  };

  mlspSettings = pkgs.replaceVars ./mlsp-settings.lua {
    nil = lib.getExe pkgs.nil;
    ty = lib.getExe pkgs.ty;
    tsc = lib.getExe' pkgs.typescript "tsc";
  };

  mlsp = pkgs.stdenvNoCC.mkDerivation {
    pname = "micro-mlsp";
    version = "0-unstable-2026-11-06";
    src = pkgs.fetchFromGitHub {
      owner = "Andriamanitra";
      repo = "mlsp";
      rev = "3312ee0549c9220df071690d6124262a469ec933";
      hash = "sha256-oL0guka66Z26durhauecITkvtqhOsYoj57ZW6HnitDQ=";
    };
    patches = [ ./mlsp-spec-fixes.patch ];
    installPhase = ''
      mkdir $out
      cp config.lua json.lua main.lua LICENSE $out/
      cat ${mlspSettings} >> $out/config.lua
    '';
  };
in
{
  options.programs.micro.languageTools = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Completion, diagnostics and format on save for Nix, Python, TypeScript and Bash: the language servers, formatters and linters, and the micro plugins that use them.";
  };

  config = lib.mkMerge [
    {
      programs.micro = {
        enable = true;
        settings = {
          tabstospaces = true;
          tabsize = 2;
          "ft:python".tabsize = 4;
          mkparents = true;
          savecursor = true;
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          clipboard = "terminal";
        };
      };

      home.sessionVariables = {
        EDITOR = "micro";
        VISUAL = "micro";
      };
    }

    (lib.mkIf cfg.languageTools {
      programs.micro.package = microWithTools;
      xdg.configFile."micro/plug/mlsp".source = mlsp;
      xdg.configFile."micro/plug/autofmt/autofmt.lua".source = autofmt;
    })
  ];
}
