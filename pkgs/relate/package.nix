# RelateDB's `relate` CLI from its upstream release binaries, used by
# modules/home/relate.nix.
#
# nixpkgs has no relate. As with pkgs/fnox, upstream's release binary is used
# instead of a build of its Rust workspace from source.
#
# Linux gets the glibc build (upstream has no static one), so its interpreter
# and libgcc_s are patched to the store's. The macOS build is signed and
# notarized, and stays as it is.
#
# To update: pkgs/relate/update.sh [version], which rewrites sources.json, then
# rebuild.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  runCommandLocal,
}:
let
  sources = lib.importJSON ./sources.json;
  inherit (stdenv.hostPlatform) system;
  platform =
    sources.platforms.${system} or (throw "relate: no release binary for ${system} in sources.json");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "relate";
  inherit (sources) version;

  src = fetchurl {
    url = "https://github.com/relatedb/relate/releases/download/v${finalAttrs.version}/${platform.asset}";
    inherit (platform) hash;
  };
  dontUnpack = true;

  nativeBuildInputs = [ makeWrapper ] ++ lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;
  buildInputs = lib.optional stdenv.hostPlatform.isLinux (lib.getLib stdenv.cc.cc);

  # The Linux binary ships with its symbol table; stripping it saves 5 of 37 MB.
  # macOS binaries stay as signed.
  stripAllList = [ "libexec" ];
  dontStrip = stdenv.hostPlatform.isDarwin;

  # The binary sits in libexec with a `.relate-package-managed` marker beside
  # it, so `relate upgrade` names the Nix way to upgrade instead of replacing a
  # file in the store (upstream's convention for package managers; Homebrew's
  # formula does the same).
  #
  # Anonymous usage metrics are on by default upstream. The wrapper turns them
  # off unless RELATE_TELEMETRY is already set; since that variable outranks
  # `relate telemetry on`, set RELATE_TELEMETRY=1 to send them.
  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/libexec/relate/relate
    echo '{"manager":"nix","upgrade":"pkgs/relate/update.sh in the nixos repo, then rebuild"}' \
      > $out/libexec/relate/.relate-package-managed
    makeWrapper $out/libexec/relate/relate $out/bin/relate \
      --set-default RELATE_TELEMETRY 0
    runHook postInstall
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME=$TMPDIR
    [[ "$($out/bin/relate --version | head -n1)" == "Relate v${finalAttrs.version}" ]]
    [[ "$($out/bin/relate --csv --noheader -c 'RETURN 1 + 2')" == 3 ]]
    [[ "$($out/bin/relate telemetry status)" == "disabled (RELATE_TELEMETRY)" ]]
    # Refused before any download.
    ! $out/bin/relate upgrade --yes 2> upgrade.err
    grep -q 'installed by nix' upgrade.err
    runHook postInstallCheck
  '';

  # The agent skill built into this binary (SKILL.md and its references), as a
  # store path of its own: relate.skill, which modules/home/relate.nix links
  # into each agent's skills directory. relate writes the same files for every
  # agent. Its `.relate-installed` marker is left out, so relate treats the
  # linked copy as foreign: `relate skill install` and `remove` leave it alone
  # (without --force), and `relate skill check` doesn't call it drift.
  passthru.skill =
    runCommandLocal "relate-skill-${finalAttrs.version}"
      {
        nativeBuildInputs = [ finalAttrs.finalPackage ];
      }
      ''
        export HOME=$TMPDIR
        mkdir -p $HOME/.claude
        relate skill install --agent claude-code
        rm $HOME/.claude/skills/relate/.relate-installed
        cp -r $HOME/.claude/skills/relate $out
        grep -qx 'version: ${finalAttrs.version}' $out/SKILL.md
      '';

  meta = {
    description = "Embedded graph database queried in Cypher, with a CLI and Bolt, HTTP and MCP servers";
    homepage = "https://relatedb.ai";
    changelog = "https://github.com/relatedb/relate/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.attrNames sources.platforms;
    mainProgram = "relate";
  };
})
