# pi with ./config.nix, for any machine with Nix, without Home Manager:
#   nix run github:nothumancode/nixos#pi
# Home Manager doesn't install this; ./default.nix writes the same
# configuration to ~/.pi/agent and installs plain pi.
#
# It keeps its own agent directory, ~/.pi/nix-agent, so it never changes a pi
# already set up on the machine; logins (`pi auth login`), sessions and npm
# packages there are separate. Set PI_CODING_AGENT_DIR to use another one,
# ~/.pi/agent included. Each run links settings.json, models.json and mcp.json
# there to the ones built from ./config.nix. A file in their place that isn't
# such a link is moved to <name>.bak, except Home Manager's links, which are
# left alone.
{
  lib,
  coreutils,
  formats,
  nodejs,
  pi,
  writeShellApplication,
}:
let
  json = formats.json { };
  files = lib.mapAttrs (name: value: json.generate "pi-${name}.json" value) (import ./config.nix);
  # By full path, so commands pi runs see the user's PATH rather than ours.
  bin = lib.getExe' coreutils;
in
writeShellApplication {
  name = "pi";
  text = ''
    agent_dir=''${PI_CODING_AGENT_DIR:-$HOME/.pi/nix-agent}
    ${bin "mkdir"} -p "$agent_dir"

    link() {
      local target=$agent_dir/$1 source=$2
      if [[ -L $target ]]; then
        case $(${bin "readlink"} "$target") in
          "$source" | */*-home-manager-files/*) return ;;
        esac
      elif [[ -e $target ]]; then
        ${bin "mv"} -f "$target" "$target.bak"
        echo "pi: moved $target to $target.bak to put this configuration in its place" >&2
      fi
      # Swapped in with a rename, so a pi starting at the same time never
      # finds the file missing.
      ${bin "ln"} -sfn "$source" "$target.$$"
      ${bin "mv"} -fT "$target.$$" "$target"
    }
    ${lib.concatLines (
      lib.mapAttrsToList (name: file: "link ${name}.json ${lib.escapeShellArg file}") files
    )}
    export PI_CODING_AGENT_DIR=$agent_dir
    # npm installs the `packages` in settings.json. One already on PATH wins.
    export PATH=''${PATH:+$PATH:}${lib.getBin nodejs}/bin
    exec ${lib.getExe pi} "$@"
  '';
  passthru = {
    unwrapped = pi;
    inherit files;
  };
  meta = {
    description = "pi with the settings, models and MCP servers of github:nothumancode/nixos";
    mainProgram = "pi";
    platforms = pi.meta.platforms or lib.platforms.all;
  };
}
