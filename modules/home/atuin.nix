{ config, lib, ... }:
let
  atuin = lib.getExe config.programs.atuin.package;

  recordBashCommands = [
    {
      matcher = "^Bash$";
      hooks = [
        {
          type = "command";
          command = "${atuin} hook claude-code";
        }
      ];
    }
  ];
in
{
  imports = [ ./claude-code.nix ];

  programs.atuin = {
    enable = true;
    daemon.enable = true;
    settings = {
      enter_accept = true;
      update_check = false;
      search_mode = "daemon-fuzzy";
      search.shells = "all";
      threads.capture = true;
    };
  };

  programs.claude-code = {
    settings.hooks = lib.genAttrs [
      "PreToolUse"
      "PostToolUse"
      "PostToolUseFailure"
    ] (_: recordBashCommands);
    mcpServers.atuin = {
      command = atuin;
      args = [ "mcp" ];
    };
  };
}
