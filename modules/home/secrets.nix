# Secrets with sops-nix. secrets/env.yaml holds environment variables: each
# top-level key is a variable name, and every key in it is exported in
# interactive shells. To add one, `sops edit secrets/env.yaml`, then rebuild.
# .agents/skills/sops-secrets covers the details.
#
# The files are encrypted with GCP KMS (.sops.yaml). On every switch and login,
# the sops-nix user service decrypts them into $XDG_RUNTIME_DIR (tmpfs; on
# macOS the per-user temporary directory) and points
# ~/.config/sops-nix/secrets/<name> at them. sops authenticates with
# Application Default Credentials (`gcloud auth application-default login`).
{ inputs, ... }:
{
  flake.modules.homeManager.secrets =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      envFile = ../../secrets/env.yaml;

      # sops encrypts values but not key names, so the variable names can be read
      # from the encrypted file: its top-level keys, except sops' own metadata.
      envNames = lib.pipe (builtins.readFile envFile) [
        (lib.splitString "\n")
        (map (builtins.match "([^[:space:]#-][^:]*):.*"))
        (lib.filter (match: match != null))
        (map lib.head)
        (lib.filter (name: name != "sops"))
      ];

      # sops with its temporary files, including the plaintext copy `sops edit`
      # opens, on tmpfs instead of /tmp on disk. The editor is Neovim without the
      # config and plugins (--clean) or a swap file (-n): format-on-save and LSP
      # servers would see the plaintext and can log it, and undo, swap and shada
      # files would keep copies of it.
      sops = pkgs.writeShellScriptBin "sops" ''
        export TMPDIR="''${XDG_RUNTIME_DIR:-''${TMPDIR:-/tmp}}"
        export SOPS_EDITOR="''${SOPS_EDITOR:-nvim --clean -n}"
        exec ${lib.getExe pkgs.sops} "$@"
      '';

      exports = lib.concatMapStrings (
        name:
        let
          path = lib.escapeShellArg config.sops.secrets.${name}.path;
        in
        ''
          if [[ -r ${path} ]]; then export ${name}="$(<${path})"; fi
        ''
      ) envNames;
    in
    {
      imports = [ inputs.sops-nix.homeManagerModules.sops ];

      assertions = map (name: {
        assertion = builtins.match "[A-Za-z_][A-Za-z0-9_]*" name != null;
        message = "secrets/env.yaml: `${name}` is not a valid environment variable name.";
      }) envNames;

      home.packages = [
        pkgs.age
        sops
      ];

      sops = {
        defaultSopsFile = envFile;
        # sops-nix requires an age or GPG key, but these files only have a GCP KMS
        # key. An empty key file passes that check and is never used.
        age.keyFile = "/dev/null";
        secrets = lib.genAttrs envNames (_: { });
      };

      # A secret whose file is missing (the service hasn't run yet, or KMS was
      # unreachable) is left unset. The same lines work in bash and zsh.
      programs.bash.initExtra = exports;
      programs.zsh.initContent = exports;
      # Link to the writable checkout, not the flake's copy in the Nix store.
      xdg.configFile."fnox/config.toml".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/fnox.toml";

      programs.fnox = {
        enable = true;
        # Upstream's release binary: nixpkgs' fnox is months behind (pkgs/fnox).
        package = pkgs.callPackage ../../pkgs/fnox/package.nix { };
        enableBashIntegration = pkgs.stdenv.hostPlatform.isLinux;
        enableZshIntegration = pkgs.stdenv.hostPlatform.isDarwin;
      };
    };
}
