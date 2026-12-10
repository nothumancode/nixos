{
  config,
  lib,
  pkgs,
  ...
}:
let
  atuin = lib.getExe config.programs.atuin.package;

  piRecordBashCommands = pkgs.runCommand "atuin-pi-extension.ts" { } ''
    HOME=$PWD ${atuin} hook install pi
    substitute .pi/agent/extensions/atuin.ts $out --replace-fail '"atuin",' '"${atuin}",'
  '';

  piAtuinMcpServer = ''
    export default function (pi) {
      pi.registerMcpServer("atuin", { command: "${atuin}", args: ["mcp"] });
    }
  '';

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

  home.file.".pi/agent/extensions/atuin.ts".source = piRecordBashCommands;
  home.file.".pi/agent/extensions/atuin-mcp.ts".text = piAtuinMcpServer;
}
