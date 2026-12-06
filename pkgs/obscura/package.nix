# Obscura, a headless browser in Rust that speaks CDP, from its upstream
# release binaries; agent-browser's engine here (modules/home/agent-browser.nix).
#
# nixpkgs' obscura lags upstream (0.2.2 on nixos-unstable, its update to 0.2.5
# stalled, when 0.2.8 was out), and later releases matter to agents: 0.2.2
# leaves links unnamed in agent-browser's snapshots, 0.2.8 names them, and
# 0.2.7 fixed iframe automation. Its build from source compiles V8 and
# BoringSSL; the binaries take seconds.
#
# These are upstream's `-stealth` archives, built with the features nixpkgs
# enables (render, stealth): `obscura` and the `obscura-worker` it starts from
# beside itself. Linux gets the glibc build (upstream has no static one), so its
# interpreter and libstdc++ are patched to the store's. The macOS build is
# signed, and stays as it is.
#
# To update: pkgs/obscura/update.sh [version], which rewrites sources.json,
# then rebuild.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:
let
  sources = lib.importJSON ./sources.json;
  inherit (stdenv.hostPlatform) system;
  platform =
    sources.platforms.${system} or (throw "obscura: no release binary for ${system} in sources.json");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "obscura";
  inherit (sources) version;

  src = fetchurl {
    url = "https://github.com/h4ckf0r0day/obscura/releases/download/v${finalAttrs.version}/${platform.asset}";
    inherit (platform) hash;
  };
  # The archive holds the two binaries, not a directory.
  sourceRoot = ".";

  nativeBuildInputs = lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;
  buildInputs = lib.optional stdenv.hostPlatform.isLinux (lib.getLib stdenv.cc.cc);

  # Upstream ships them stripped; macOS binaries stay as signed.
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/bin obscura obscura-worker
    runHook postInstall
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME=$TMPDIR
    [[ "$($out/bin/obscura --version)" == "obscura ${finalAttrs.version}" ]]
    # A page whose script runs, offline.
    echo '<p id=p>no</p><script>p.textContent = "js " + (1 + 2)</script>' > page.html
    $out/bin/obscura fetch --dump text "file://$PWD/page.html" | grep -qx 'js 3'
    runHook postInstallCheck
  '';

  meta = {
    description = "Headless browser for AI agents and web scraping";
    homepage = "https://github.com/h4ckf0r0day/obscura";
    changelog = "https://github.com/h4ckf0r0day/obscura/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.attrNames sources.platforms;
    mainProgram = "obscura";
  };
})
