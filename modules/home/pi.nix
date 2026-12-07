# pi, the coding agent, with its settings, models, skills, npm packages and MCP
# servers. Also a package, `nix run .#pi`, below.
{ config, inputs, ... }:
let
  # What configures pi in homeManager.core: this file and tmux's agent-status
  # extension (./tmux).
  modules = with config.flake.modules.homeManager; [
    pi
    tmux
  ];
in
{
  # pi with this config, without Home Manager or an install: `nix run .#pi --
  # <args>` here, `nix run github:nothumancode/nixos#pi` anywhere. It keeps
  # its own agent directory, ~/.local/state/nix-run/pi, apart from ~/.pi/agent:
  # this config's files are linked in on every start, and what pi writes there
  # (logins, sessions) stays. Sign in with /login or the providers' API keys
  # (OPENAI_API_KEY, OPENROUTER_API_KEY, RADIUS_API_KEY).
  perSystem =
    {
      homeConfig,
      homeFilesIn,
      pkgs,
      ...
    }:
    let
      hm = homeConfig modules;
    in
    {
      packages.pi = pkgs.writeShellApplication {
        name = "pi";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.findutils
        ];
        text = ''
          dir=''${XDG_STATE_HOME:-$HOME/.local/state}/nix-run/pi
          mkdir -p "$dir"
          # Links from an earlier start go first, so files this version dropped go too.
          find "$dir" -type l -lname '/nix/store/*' -delete
          cp -rs --no-preserve=mode --remove-destination ${homeFilesIn hm ".pi/agent"}/. "$dir"
          export PI_CODING_AGENT_DIR=$dir
          exec ${hm.programs.pi-coding-agent.package}/bin/pi "$@"
        '';
      };
    };

  flake.modules.homeManager.pi =
    {
      lib,
      pkgs,
      ...
    }:
    let
      piCodingAgent = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi;

      # pi packages from npm, pinned and fetched by Nix. pi loads a local path in
      # place, so it installs nothing when it starts (16 s in a fresh sandbox) and
      # every machine runs the same versions. None has dependencies of its own; pi
      # provides their peer dependencies. To update one, change its version and
      # integrity (`npm view <name>@<version> dist.integrity`).
      piPackage =
        {
          name,
          version,
          integrity,
        }:
        let
          base = lib.last (lib.splitString "/" name);
          tarball = pkgs.fetchurl {
            url = "https://registry.npmjs.org/${name}/-/${base}-${version}.tgz";
            hash = integrity;
          };
        in
        pkgs.runCommand "pi-package-${base}-${version}" { } ''
          mkdir $out
          tar -xzf ${tarball} -C $out --strip-components=1
        '';
      piPackages = map piPackage [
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
      ];
      defaultModel = "gpt-6.2-astra";
      defaultProvider = "openai";
      defaultThinkingLevel = "xhigh";
      # The Radius MCP server signs in through pi's radius provider
      # (auth.provider), so it sends whatever credential the provider has, as
      # `Authorization: Bearer`: the stored `/login radius` first, otherwise
      # RADIUS_API_KEY (sandboxes). With neither, pi asks to sign in; nothing here
      # needs the variable at activation.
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
        inlineFooter = false;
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
        thinkingPeek.lines = 1;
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
        settings = {
          inherit defaultModel defaultProvider defaultThinkingLevel;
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
          enableInstallTelemetry = false;
          quietStartup = true;
          collapseChangelog = true;
          hideThinkingBlock = true;
          showCacheMissNotices = true;
          transport = "auto";
          defaultProjectTrust = "always";
          defaultTools = [ "+codemode" ];
          terminal.showTerminalProgress = true;
          packages = map toString piPackages;
          # Pi discovers SKILL.md recursively, including plugins/<plugin>/skills/.
          skills = [
            "${inputs.agent-skills}/skills"
            "${inputs.agent-skills}/plugins"
          ];
          compaction = {
            enabled = false;
          };
          idleCompaction = {
            enabled = true;
            tokenThreshold = 200000;
            idleMinutes = 5;
          };
        };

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
    };
}
