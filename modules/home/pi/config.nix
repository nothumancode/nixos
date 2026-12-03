# pi's configuration, the one place to change it. Each attribute becomes the
# file of the same name in pi's agent directory (settings.json, models.json,
# mcp.json). Two things read it:
#   - ./default.nix, the Home Manager module, writes it to ~/.pi/agent;
#   - ./package.nix, pi on its own (`nix run github:nothumancode/nixos#pi`).
# Settings added in the Home Manager module instead would reach only the first.
{
  settings = {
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
    enableInstallTelemetry = false;
    quietStartup = true;
    collapseChangelog = true;
    hideThinkingBlock = true;
    showCacheMissNotices = true;
    transport = "auto";
    defaultProjectTrust = "always";
    defaultTools = [ "+codemode" ];
    terminal.showTerminalProgress = true;
    packages = [
      "npm:pi-acp-provider"
      "npm:@nothumanwork/pi-worktree"
      "npm:@nothumanwork/pi-idle-compaction"
    ];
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

  mcp = {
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
}
