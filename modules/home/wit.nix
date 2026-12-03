# wit (github:thehumanworks/wit): read, search and navigate GitHub repositories
# from the CLI (`wit`) and over MCP (`wit-mcp`). It authenticates with the gh
# login (modules/home/gh.nix) or GH_TOKEN. Public reads try wit's hosted pack
# cache before cloning; `programs.wit.cacheUrl = "off";` turns that off.
{ inputs, ... }:
{
  flake.modules.homeManager.wit =
    { ... }:
    {
      imports = [ inputs.wit.homeManagerModules.default ];

      programs.wit.enable = true;
    };
}
