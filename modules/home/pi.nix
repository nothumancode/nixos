{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  piCodingAgent = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi;

  npmBaseName = name: lib.last (lib.splitString "/" name);

  fetchNpmTarball =
    {
      name,
      version,
      integrity,
    }:
    pkgs.fetchurl {
      url = "https://registry.npmjs.org/${name}/-/${npmBaseName name}-${version}.tgz";
      hash = integrity;
    };

  fetchPiPackage =
    {
      name,
      version,
      integrity,
      dependencies ? [ ],
    }:
    let
      unpackDependency = dependency: ''
        mkdir -p $out/node_modules/${dependency.name}
        tar -xzf ${fetchNpmTarball dependency} -C $out/node_modules/${dependency.name} --strip-components=1
      '';
    in
    pkgs.runCommand "pi-package-${npmBaseName name}-${version}" { } ''
      mkdir $out
      tar -xzf ${fetchNpmTarball { inherit name version integrity; }} -C $out --strip-components=1
      ${lib.concatMapStrings unpackDependency dependencies}
    '';

  pinnedPiPackages = map fetchPiPackage [
    {
      name = "pi-open-tui";
      version = "0.4.10";
      integrity = "sha512-feKaxcrfnVlAI0a6nU3NexBTEdE29pCmrDFv4c5JUhC+GZ20iGcR4d3X/MV72SuCUsQyNjYpegDQaNq17QrfTQ==";
      dependencies = [
        {
          name = "diff";
          version = "9.0.0";
          integrity = "sha512-svtcdpS8CgJyqAjEQIXdb3OjhFVVYjzGAPO8WGCmRbrml64SPw/jJD4GoE98aR7r25A0XcgrK3F02yw9R/vhQw==";
        }
      ];
    }
    {
      name = "@nothumanwork/pi-worktree";
      version = "0.1.0";
      integrity = "sha512-//SQujyV5Ukt6FQ1PmTqjXJi05PyvyEY3BHpkpF7/6/Jc170P1auMcAdGY9Fy6kzsumFZRFFpSglQlhsiV+Cag==";
    }
    {
      name = "@nothumanwork/pi-idle-compaction";
      version = "0.1.0";
      integrity = "sha512-BSbpdZUa4PKEdsndDDlY9Wj8FVA8EZ6Fv+5XHrME3kC18nrrTH4LC3tfX1ViPDt1GWDSdseN2fz0dsCCxC3aYg==";
    }
    {
      name = "@nothumanwork/pi-context-management";
      version = "0.1.1";
      integrity = "sha512-iTOJ31Lw5RYa8/zBiJurFtYA03wjJRlNz8gCtQ0NJOWZZflTaaT1KPU1pizaFKTM5eqjpXLuNFyT+kCX3IYcpA==";
    }
  ];

  modelDefaults = {
    defaultModel = "gpt-6.2-astra";
    defaultProvider = "openai";
    defaultThinkingLevel = "xhigh";
    enabledModels = [
      "openai/gpt-6.2-sol"
      "openai/gpt-6.2-astra"
      "openai/gpt-6.1-terra"
      "openrouter/anthropic/claude-opus-5.5"
      "openrouter/anthropic/claude-sonnet-5.5"
      "openrouter/anthropic/claude-haiku-5.5"
      "openrouter/anthropic/claude-fable-5.2"
      "radius/recursive/flint"
      "radius/glm-5.3-flash"
      "radius/gemini-4-neon"
    ];
    modelThinkingLevels = {
      "openrouter/anthropic/claude-fable-5.2" = "medium";
      "radius/glm-5.3-flash" = "max";
      "radius/gemini-4-neon" = "high";
    };
  };

  behaviourDefaults = {
    transport = "auto";
    defaultProjectTrust = "always";
    defaultTools = [ "+codemode" ];
    enableInstallTelemetry = false;
  };

  tuiDefaults = {
    quietStartup = true;
    collapseChangelog = true;
    hideThinkingBlock = true;
    showCacheMissNotices = true;
    terminal.showTerminalProgress = true;
  };

  extensionDefaults = {
    packages = map toString pinnedPiPackages;
    skills = [
      "${inputs.agent-skills}/skills"
      "${inputs.agent-skills}/plugins"
    ];
  };

  compactionDefaults = {
    compaction.enabled = false;
    idleCompaction = {
      enabled = true;
      tokenThreshold = 200000;
      idleMinutes = 5;
    };
  };

  mcpJson = builtins.toJSON {
    "$schema" = "https://pi.dev/schemas/mcp.schema.json";
    mcpServers = {
      radius = {
        url = "https://radius.pi.dev/mcp";
        type = "http";
        auth = {
          provider = "radius";
        };
      };
    };
  };

  openTuiJson = (pkgs.formats.json { }).generate "open-tui.json" {
    enabled = true;
    header = true;
    inlineFooter = true;
    copyButtons = true;
    settingsLanguage = "en";
    cursorStyle = "block";
    icons.mode = "unicode";
    footerSegments = {
      cwd = true;
      hostname = false;
      sessionName = false;
      gitBranch = true;
      gitStatus = true;
      gitCommit = false;
      runtime = true;
      context = true;
      contextBar = true;
      tokens = true;
      cost = true;
      liveTps = true;
      extensionSegments = true;
      extensionStatuses = true;
      capitalizeProviderName = true;
      nerdIconSpacing = false;
    };
    telemetry = {
      enabled = false;
      tps = true;
      ttft = true;
      duration = true;
      tokens = true;
      stalls = true;
      cost = true;
    };
    toolView = {
      mode = "compact";
      extensionTools = true;
      exclude = [ ];
    };
  };
in
{
  programs.pi-coding-agent = {
    enable = true;
    package = piCodingAgent;
    settings = lib.mkMerge [
      modelDefaults
      behaviourDefaults
      tuiDefaults
      extensionDefaults
      compactionDefaults
    ];

    models = {
      "$schema" = "https://pi.dev/schemas/models.schema.json";
      providers = {
        openai.modelOverrides = {
          "gpt-6.2-astra".contextWindow = 272000;
          "gpt-6.2-sol".contextWindow = 272000;
        };
        openrouter.modelOverrides = {
          "anthropic/claude-opus-5.5".contextWindow = 272000;
          "anthropic/claude-sonnet-5.5".contextWindow = 272000;
          "anthropic/claude-haiku-5.5".contextWindow = 272000;
          "anthropic/claude-fable-5.2".contextWindow = 272000;
        };
        radius.modelOverrides = {
          "gemini-4-neon".contextWindow = 272000;
        };
      };
    };
  };

  home.file.".pi/agent/mcp.json".text = mcpJson;
  home.file.".pi/agent/open-tui.json".source = openTuiJson;
}
