{
  flake.modules.homeManager.mcp = {
    programs.mcp = {
      enable = true;
      servers = {
        radius = {
          url = "https://radius.pi.dev/mcp";
          headers = {
            authorization = "Bearer \${RADIUS_API_KEY}";
          };
        };
      };
    };
  };
}
