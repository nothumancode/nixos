{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  claudeCode = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;

  claude-channel = pkgs.writeShellApplication {
    name = "claude-channel";
    text = ''
      channels=()
      while (( $# )) && [[ $1 != -* ]]; do
        if [[ $1 == *:* ]]; then
          channels+=("$1")
        else
          channels+=("server:$1")
        fi
        shift
      done

      if (( ''${#channels[@]} == 0 )); then
        echo "usage: claude-channel <server>... [claude options] [-- prompt]" >&2
        echo "  e.g. claude-channel webhook --resume" >&2
        exit 2
      fi

      exec ${config.programs.claude-code.finalPackage}/bin/claude \
        --dangerously-load-development-channels "''${channels[@]}" "$@"
    '';
  };

  modelDefaults = {
    model = "claude-opus-5-5";
    advisor = "fable";
    modelSettings = {
      "claude-mythos-5-2".effortLevel = "high";
      "claude-fable-5-2".effortLevel = "high";
      "claude-opus-5-5".effortLevel = "xhigh";
    };
  };
  permissionDefaults = {
    permissions.defaultMode = "auto";
    skipDangerousModePermissionPrompt = true;
  };
  behaviourDefaults = {
    awaySummaryEnabled = true;
    autoMemoryEnabled = true;
    outputStyle = "Default";
    attribution = false;
    channelsEnabled = true;
  };
  tuiDefaults = {
    tui = "fullscreen";
    theme = "auto";
    spinnerTipsEnabled = false;
    showThinkingSummaries = true;
    showTurnDuration = true;
    terminalProgressBarEnabled = true;
    copyOnSelect = true;
    autoScrollEnabled = true;
    bashEditDiffEnabled = true;
  };
  pluginDefaults = {
    extraKnownMarketplaces = {
      "claude-mods".source = {
        source = "git";
        url = "https://github.com/thehumanworks/claude-mods.git";
      };
      "nothumancode".source = {
        source = "git";
        url = "https://github.com/nothumancode/agents.git";
      };
    };
    enabledPlugins = {
      "turn-stats@claude-mods" = true;
      "lean-code@nothumancode" = true;
      "images@nothumancode" = true;
    };
  };
  cachingDefaults = {
    promptCacheTtl = "1h";
    subagentPromptCacheTtl = "1h";
  };
  compactionDefaults = {
    env.CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS = "150000";
    autoCompactEnabled = true;
    autoCompactWindow = 400000;
    idleCompaction = true;
    precomputeCompactionEnabled = true;
  };
  telemetryDefaults = {
    env = {
      CLAUDE_CODE_ENABLE_TELEMETRY = "1";
      CLAUDE_CODE_ENHANCED_TELEMETRY_BETA = "1";
      OTEL_TRACES_EXPORTER = "otlp";
      OTEL_METRICS_EXPORTER = "otlp";
      OTEL_LOGS_EXPORTER = "otlp";
      OTEL_EXPORTER_OTLP_PROTOCOL = "http/protobuf";
      OTEL_EXPORTER_OTLP_ENDPOINT = "https://logfire-eu.pydantic.dev";
      OTEL_LOG_USER_PROMPTS = "1";
      OTEL_LOG_ASSISTANT_RESPONSES = "1";
      OTEL_LOG_TOOL_DETAILS = "1";
      OTEL_LOG_TOOL_CONTENT = "1";
      OTEL_SERVICE_NAME = "claude-code";
      OTEL_RESOURCE_INCLUDE_HOST = "1";
      OTEL_METRICS_INCLUDE_REPOSITORY = "true";
    };
    otelHeadersHelper = "${lib.getExe pkgs.jq} -nc '{Authorization: env.LOGFIRE_TOKEN}'";
  };
in
{
  programs.mcp = {
    enable = true;
    servers.radius = {
      url = "https://radius.pi.dev/mcp";
      headers.authorization = "Bearer \${RADIUS_API_KEY}";
    };
  };

  home.packages = [ claude-channel ];

  programs.claude-code = {
    enable = true;
    package = claudeCode;
    enableMcpIntegration = true;
    settings = lib.mkMerge [
      modelDefaults
      permissionDefaults
      behaviourDefaults
      tuiDefaults
      pluginDefaults
      cachingDefaults
      compactionDefaults
      telemetryDefaults
    ];
    skills.brief-me = "${inputs.agent-skills}/skills/brief-me";
  };
}
