# Home Manager config for sandboxes (homeConfigurations.sandbox), which
# ./image.nix bakes into the sandbox image: homeManager.core only, as root.
#
# Secrets come from the platform as environment variables (Modal Secrets,
# Vercel environment variables), not from sops: ANTHROPIC_API_KEY or
# CLAUDE_CODE_OAUTH_TOKEN for Claude Code; OPENAI_API_KEY, OPENROUTER_API_KEY
# and RADIUS_API_KEY for pi (RADIUS_API_KEY also signs in to the Radius MCP
# server); GH_TOKEN for gh and git. Each is optional: the config doesn't read
# them, so a missing one only leaves that tool signed out.
{
  config,
  inputs,
  withSystem,
  ...
}:
{
  flake.homeConfigurations.sandbox = withSystem "x86_64-linux" (
    { pkgs, ... }:
    inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [
        {
          imports = [ config.flake.modules.homeManager.core ];

          home.username = "root";
          home.homeDirectory = "/root";

          # About 2 GB of language servers, mostly the Rust toolchain. Agents in a
          # sandbox use the project's own tools (nix develop); a smaller image starts
          # sooner.
          programs.neovim.languageTools = false;

          # enabling bash integration with fnox for sandboxes
          programs.fnox.enableBashIntegration = true;

          # Lets Claude Code skip permission prompts as root
          # (--dangerously-skip-permissions), which it allows only in sandboxes.
          home.sessionVariables.IS_SANDBOX = "1";
        }
      ];
    }
  );
}
