{
  config,
  lib,
  pkgs,
  ...
}:
let
  fnox = lib.getExe config.programs.fnox.package;
  globalFnoxConfig = "${config.xdg.configHome}/fnox/config.toml";

  otlpToLogfire = {
    OTEL_TRACES_EXPORTER = "otlp";
    OTEL_METRICS_EXPORTER = "otlp";
    OTEL_LOGS_EXPORTER = "otlp";
    OTEL_EXPORTER_OTLP_PROTOCOL = "http/protobuf";
    OTEL_EXPORTER_OTLP_ENDPOINT = "https://logfire-eu.pydantic.dev";
    OTEL_LOG_USER_PROMPTS = "1";
    OTEL_LOG_ASSISTANT_RESPONSES = "1";
    OTEL_LOG_TOOL_DETAILS = "1";
    OTEL_LOG_TOOL_CONTENT = "1";
  };

  logfire-token = pkgs.writeShellApplication {
    name = "logfire-token";
    text = ''
      if [[ -n "''${LOGFIRE_TOKEN:-}" ]]; then
        printf '%s' "$LOGFIRE_TOKEN"
      else
        ${fnox} --config ${lib.escapeShellArg globalFnoxConfig} --if-missing error get LOGFIRE_TOKEN
      fi
    '';
  };

  claude-otel-headers = pkgs.writeShellApplication {
    name = "claude-otel-headers";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      token="$(${lib.getExe logfire-token})"
      jq -nc --arg token "$token" '{Authorization: $token}'
    '';
  };

  claudeTelemetry = {
    env = {
      CLAUDE_CODE_ENABLE_TELEMETRY = "1";
      CLAUDE_CODE_ENHANCED_TELEMETRY_BETA = "1";
      OTEL_RESOURCE_INCLUDE_HOST = "1";
      OTEL_METRICS_INCLUDE_REPOSITORY = "true";
    };
    otelHeadersHelper = lib.getExe claude-otel-headers;
  };

  piOpentelemetryVersion = "0.1.1";
  piOpentelemetry = pkgs.buildNpmPackage {
    pname = "pi-opentelemetry";
    version = piOpentelemetryVersion;
    src = pkgs.fetchurl {
      url = "https://registry.npmjs.org/@desek/pi-opentelemetry/-/pi-opentelemetry-${piOpentelemetryVersion}.tgz";
      hash = "sha512-JV2Nq47N93b56QlSKdB9WCeSn+turReQE5qYecTXgbJhbvKK34/YYIeRYh49ZhYOf0Rf/IScdMyvUoN43dmWZA==";
    };
    postPatch = ''
      ${lib.getExe pkgs.jq} 'del(.devDependencies)' package.json > package.json.new
      mv package.json.new package.json
      cp ${./pi-opentelemetry-lock.json} package-lock.json
    '';
    npmDepsHash = "sha256-52xkZ1GU6b33KjolsMir1BtMyWEvhk4OX9o8dRjuKTs=";
    dontNpmBuild = true;
  };

  exportPiTelemetryEnv = lib.concatLines (
    lib.mapAttrsToList (name: value: "export ${name}=${lib.escapeShellArg value}") (
      otlpToLogfire // { PI_OTEL_ENABLE = "1"; }
    )
  );

  piWithTelemetry = pkgs.writeShellApplication {
    name = "pi";
    text = ''
      if token="$(${lib.getExe logfire-token})"; then
        ${exportPiTelemetryEnv}
        export OTEL_EXPORTER_OTLP_HEADERS="Authorization=$token"
      else
        echo "pi: no LOGFIRE_TOKEN, starting without telemetry" >&2
        export PI_OTEL_ENABLE=0
      fi
      exec ${config.programs.pi-coding-agent.package}/bin/pi "$@"
    '';
  };
in
{
  imports = [
    ../claude.nix
    ../fnox.nix
    ../pi.nix
  ];

  programs.claude-code.settings = lib.mkMerge [
    { env = otlpToLogfire; }
    claudeTelemetry
  ];

  programs.pi-coding-agent.settings.packages = [
    "${piOpentelemetry}/lib/node_modules/@desek/pi-opentelemetry"
  ];

  home.packages = [ (lib.hiPrio piWithTelemetry) ];
}
