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

  stripAllList = [ "libexec" ];
  dontStrip = stdenv.hostPlatform.isDarwin;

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
    ! $out/bin/relate upgrade --yes 2> upgrade.err
    grep -q 'installed by nix' upgrade.err
    runHook postInstallCheck
  '';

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
