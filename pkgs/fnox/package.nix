# fnox from its upstream release binaries, used by modules/home/secrets.nix.
#
# nixpkgs' fnox trails upstream by months (1.42.1 on every branch, master
# included, when 1.51.0 was out), and building it from source (the jdx/fnox
# flake) compiles hundreds of crates (cloud SDKs, aws-lc) for over ten minutes;
# that build froze the WSL machine in December 2026. The binaries take seconds.
#
# Linux gets the static musl build: it runs as is and has every provider except
# FIDO2, which needs libudev and a USB key. The macOS build links only system
# libraries.
#
# To update: pkgs/fnox/update.sh [version], which rewrites sources.json, then
# rebuild.
{
  lib,
  stdenv,
  fetchurl,
  installShellFiles,
  makeWrapper,
}:
let
  sources = lib.importJSON ./sources.json;
  inherit (stdenv.hostPlatform) system;
  platform =
    sources.platforms.${system} or (throw "fnox: no release binary for ${system} in sources.json");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "fnox";
  inherit (sources) version;

  src = fetchurl {
    url = "https://github.com/jdx/fnox/releases/download/v${finalAttrs.version}/fnox-${platform.target}.tar.gz";
    inherit (platform) hash;
  };
  # The archive holds the bare binary, not a directory.
  sourceRoot = ".";

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  # The Linux binary keeps its symbol table; stripping it saves 22 of 88 MB.
  # macOS binaries stay as signed.
  stripAllList = [ "bin" ];
  dontStrip = stdenv.hostPlatform.isDarwin;

  installPhase = ''
    runHook preInstall
    install -Dm755 fnox $out/bin/fnox
    runHook postInstall
  '';

  # Traces go to the same terminal as the child TUI. Disable tracing, not
  # stderr: command errors and the child's own output must still get through.
  postFixup = ''
    wrapProgram $out/bin/fnox --run '
      # The internal per-prompt hook has a fast path only when RUST_LOG is unset.
      if [[ ! -v RUST_LOG && $1 != hook-env ]]; then
        export RUST_LOG=off
        for arg in "$@"; do
          case $arg in
            --) break ;;
            -v | --verbose) unset RUST_LOG; break ;;
          esac
        done
      fi

      # `activate` embeds current_exe() in the shell function. Point it back
      # at this wrapper or interactive fnox calls bypass the filter entirely.
      if [[ $1 == activate ]]; then
        bin=${placeholder "out"}/bin
        hook="$("$bin/.fnox-wrapped" "$@")" || exit $?
        printf "%s\n" "''${hook//"$bin/.fnox-wrapped"/"$bin/fnox"}"
        exit
      fi'
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd fnox \
      --bash <($out/bin/fnox completion bash) \
      --zsh <($out/bin/fnox completion zsh) \
      --fish <($out/bin/fnox completion fish)
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    [[ "$($out/bin/fnox --version)" == "fnox ${finalAttrs.version}" ]]
    for shell in bash zsh; do
      hook="$($out/bin/fnox activate "$shell")"
      [[ $hook == *"$out/bin/fnox"* && $hook != *".fnox-wrapped"* ]]
    done
    runHook postInstallCheck
  '';

  meta = {
    description = "Flexible secret management tool supporting multiple providers and encryption methods";
    homepage = "https://github.com/jdx/fnox";
    changelog = "https://github.com/jdx/fnox/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.attrNames sources.platforms;
    mainProgram = "fnox";
  };
})
