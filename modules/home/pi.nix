{ inputs, ... }:
{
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
          name = "pi-acp-provider";
          version = "1.2.1";
          integrity = "sha512-a0Cs4q4stJOezSMN856zpis2uBdforO3Mi4kAFaQ+b9ErSxQ8XdjDNGmXnQnXKD1gAagLCMJUbXcmIJUbAe51g==";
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
          idleCompaction = {
            enabled = true;
            tokenThreshold = 100000;
            idleMinutes = 5;
          };
        };

        models = {
          "$schema" = "https://pi.dev/schemas/models.schema.json";
          providers = {
            openai.modelOverrides = {
              "gpt-6.2-astra".contextWindow = 500000;
              "gpt-6.2-sol".contextWindow = 500000;
            };
            openrouter.modelOverrides = {
              "anthropic/claude-opus-5.5".contextWindow = 500000;
              "anthropic/claude-sonnet-5.5".contextWindow = 500000;
              "anthropic/claude-haiku-5.5".contextWindow = 500000;
              "anthropic/claude-fable-5.2".contextWindow = 500000;
            };
            radius.modelOverrides = {
              "gemini-4-neon".contextWindow = 500000;
            };
          };
        };
      };

      home.file.".pi/agent/mcp.json".text = mcpJson;
    };
}
