# Claude Code, with its settings, plugins and MCP servers. Also a package,
# `nix run .#claude`, below.
{ config, inputs, ... }:
let
  # What configures Claude Code in homeManager.core: this file, the shared MCP
  # servers (./mcp.nix) and tmux's agent-status hooks (./tmux). Rex's skill and
  # hook (./rex.nix) are machine-only.
  modules = with config.flake.modules.homeManager; [
    claude
    mcp
    tmux
  ];
in
{
  # Claude Code with this config, without Home Manager or an install:
  # `nix run .#claude -- <args>` here, `nix run github:nothumancode/nixos#claude`
  # anywhere. It keeps its own config directory, ~/.local/state/nix-run/claude,
  # apart from ~/.claude: this config's files are linked in on every start, and
  # what Claude Code writes there (login, sessions, plugins, memory) stays. Sign
  # in with /login or ANTHROPIC_API_KEY.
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
      packages.claude = pkgs.writeShellApplication {
        name = "claude";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.findutils
        ];
        text = ''
          dir=''${XDG_STATE_HOME:-$HOME/.local/state}/nix-run/claude
          mkdir -p "$dir"
          # Links from an earlier start go first, so files this version dropped go too.
          find "$dir" -type l -lname '/nix/store/*' -delete
          cp -rs --no-preserve=mode --remove-destination ${homeFilesIn hm ".claude"}/. "$dir"
          export CLAUDE_CONFIG_DIR=$dir
          exec ${hm.programs.claude-code.finalPackage}/bin/claude "$@"
        '';
      };
    };

  flake.modules.homeManager.claude =
    { pkgs, ... }:

    let
      claudeCode = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
    in
    {
      programs.claude-code = {
        enable = true;
        package = claudeCode;
        enableMcpIntegration = true;
        settings = {
          env = {
            CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS = "100000";
          };
          permissions = {
            defaultMode = "auto";
          };
          model = "claude-opus-5-5";
          modelSettings = {
            "claude-mythos-5-2" = {
              effortLevel = "high";
            };
            "claude-fable-5-2" = {
              effortLevel = "high";
            };
            "claude-opus-5-5" = {
              effortLevel = "xhigh";
            };
          };
          promptCacheTtl = "1h";
          subagentPromptCacheTtl = "1h";
          enableWorkflows = true;
          advisor = "fable";
          autoCompactEnabled = true;
          autoCompactWindow = 400000;
          idleCompaction = true;
          awaySummaryEnabled = true;
          autoMemoryEnabled = true;
          theme = "auto";
          tui = "fullscreen";
          outputStyle = "Concise";
          effortLevel = "high";
          spinnerTipsEnabled = false;
          showThinkingSummaries = true;
          showTurnDuration = true;
          terminalProgressBarEnabled = true;
          copyOnSelect = true;
          autoScrollEnabled = true;
          bashEditDiffEnabled = true;
          skipDangerousModePermissionPrompt = true;
          attribution = {
            commit = "";
            pr = "";
            sessionUrl = false;
          };
          channelsEnabled = true;
          extraKnownMarketplaces = {
            "claude-mods" = {
              source = {
                source = "git";
                url = "https://github.com/thehumanworks/claude-mods.git";
              };
            };
            "nothumancode" = {
              source = {
                source = "git";
                url = "https://github.com/nothumancode/agents.git";
              };
            };
          };
          enabledPlugins = {
            "turn-stats@claude-mods" = true;
            "lean-code@nothumancode" = true;
            "images@nothumancode" = true;
          };
        };
      };
    };
}
