# dotenvx from its upstream release binaries, used by modules/home/dotenvx.nix:
# the 3.0 release candidates, with the features in sources.json. That's
# upstream's default build (run, get, set, del, encrypt, decrypt, keypair,
# install, auth, sdk, .env.keys) plus Armor (remote key custody), 1Password
# (private keys kept in 1Password, through its CLI, `op`) and protect (checks
# for secrets before commits), without telemetry. The installer makes the same
# with
#
#   curl -sfS 'https://dotenvx.sh?version=<version>' | sh
#   dotenvx install --add armor,1password,protect --remove telemetry
#
# nixpkgs has only the 1.x npm package; 3.0 is a Rust rewrite whose binaries
# come from install.dotenvx.com, which publishes only its default and armor
# builds. Other sets of features are built on request for a logged-in account
# and aren't published, so pkgs/dotenvx/update.sh copies them to a release of
# this repository, which this fetches. To update, or to change the features:
# pkgs/dotenvx/update.sh [version], which rewrites sources.json, then rebuild.
#
# Linux gets the glibc build (upstream has no static one), so its interpreter
# and libgcc_s are patched to the store's. The macOS build stays as it is.
#
# Armor uses Mozilla's roots compiled into the binary, not the system store, so
# it can't reach armor.dotenvx.com through a TLS-inspecting proxy (Zscaler, the
# fnox proxy). Commands working on local files and .env.keys need no network.
#
# `dotenvx install` (adding or removing features, updating) rewrites the binary
# in place, which the store doesn't allow; update.sh does those here.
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
    sources.platforms.${system} or (throw "dotenvx: no release binary for ${system} in sources.json");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "dotenvx";
  inherit (sources) version;

  src = fetchurl {
    url = "https://github.com/${sources.repo}/releases/download/dotenvx-v${finalAttrs.version}/dotenvx-${finalAttrs.version}-${platform.platform}-${sources.build}.tar.gz";
    inherit (platform) hash;
  };
  # The archive holds the bare binary, not a directory.
  sourceRoot = ".";

  nativeBuildInputs = lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;
  buildInputs = lib.optional stdenv.hostPlatform.isLinux (lib.getLib stdenv.cc.cc);

  # The Linux binary keeps its symbol table; macOS binaries stay as built.
  stripAllList = [ "bin" ];
  dontStrip = stdenv.hostPlatform.isDarwin;

  # dx is the short name the installer links too. Redistributing the binary
  # needs dotenvx's licence beside it (BSD-3-Clause).
  installPhase = ''
    runHook preInstall
    install -Dm755 dotenvx $out/bin/dotenvx
    ln -s dotenvx $out/bin/dx
    install -Dm644 ${./LICENSE} $out/share/licenses/dotenvx/LICENSE
    runHook postInstall
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME=$TMPDIR
    [[ "$($out/bin/dotenvx --version)" == "${finalAttrs.version}" ]]
    $out/bin/dx info | grep -q '"build":"${sources.build}"'
    for command in armor 1password protect; do
      $out/bin/dotenvx help | grep -q "^  $command "
    done
    # Encrypt a value and read it back, all offline.
    cd "$(mktemp -d)"
    echo 'HELLO=World' > .env
    $out/bin/dotenvx encrypt
    ! grep -q World .env
    [[ "$($out/bin/dotenvx run --quiet -- sh -c 'echo $HELLO')" == World ]]
    runHook postInstallCheck
  '';

  meta = {
    description = "Secure dotenv: encrypted .env files, with Armor and 1Password for key custody";
    homepage = "https://dotenvx.com";
    changelog = "https://github.com/dotenvx/dotenvx/blob/main/CHANGELOG.md";
    # As LICENSE in its npm packages, which carry the same binaries; the 3.0
    # source (dotenvx/forge) isn't public.
    license = lib.licenses.bsd3;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.attrNames sources.platforms;
    mainProgram = "dotenvx";
  };
})
