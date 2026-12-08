{ inputs, pkgs }:
let
  inherit (pkgs) lib;

  evalHomeModule =
    module:
    (inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = { inherit inputs; };
      modules = [
        module
        {
          home.username = "nix-run";
          home.homeDirectory = "/var/empty";
          home.stateVersion = "26.05";
        }
      ];
    }).config;

  homeFilesUnder =
    home: dir:
    pkgs.runCommandLocal "home-files-${lib.replaceStrings [ "/" "." ] [ "-" "" ] dir}" { } ''
      cp -r ${home.home-files}/${dir} $out
    '';

  agentWithOwnConfigDir =
    {
      name,
      configDirVariable,
      configFiles,
      exe,
    }:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [
        pkgs.coreutils
        pkgs.findutils
      ];
      text = ''
        config_dir=''${XDG_STATE_HOME:-$HOME/.local/state}/nix-run/${name}
        mkdir -p "$config_dir"
        chmod 700 "$config_dir"
        find "$config_dir" -type l -lname '/nix/store/*' -delete
        cp -rs --no-preserve=mode --remove-destination ${configFiles}/. "$config_dir"
        export ${configDirVariable}=$config_dir
        exec ${exe} "$@"
      '';
    };

  claude = evalHomeModule ./modules/home/claude.nix;
  codex = evalHomeModule ./modules/home/codex.nix;
  pi = evalHomeModule ./modules/home/pi.nix;
in
{
  claude = agentWithOwnConfigDir {
    name = "claude";
    configDirVariable = "CLAUDE_CONFIG_DIR";
    configFiles = homeFilesUnder claude ".claude";
    exe = "${claude.programs.claude-code.finalPackage}/bin/claude";
  };

  codex = agentWithOwnConfigDir {
    name = "codex";
    configDirVariable = "CODEX_HOME";
    configFiles = homeFilesUnder codex ".codex";
    exe = "${codex.programs.codex.package}/bin/codex";
  };

  pi = agentWithOwnConfigDir {
    name = "pi";
    configDirVariable = "PI_CODING_AGENT_DIR";
    configFiles = homeFilesUnder pi ".pi/agent";
    exe = "${pi.programs.pi-coding-agent.package}/bin/pi";
  };

  fnox = pkgs.callPackage ./pkgs/fnox/package.nix { };
  relate = pkgs.callPackage ./pkgs/relate/package.nix { };
}
