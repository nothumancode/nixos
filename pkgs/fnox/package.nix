{
  lib,
  stdenv,
  fetchurl,
  installShellFiles,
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
  sourceRoot = ".";

  nativeBuildInputs = [ installShellFiles ];

  stripAllList = [ "bin" ];
  dontStrip = stdenv.hostPlatform.isDarwin;

  installPhase = ''
    runHook preInstall
    install -Dm755 fnox $out/bin/fnox
    runHook postInstall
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
      [[ $hook == *"$out/bin/fnox"* ]]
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
