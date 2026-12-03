# npm's user config (~/.npmrc, read-only, so `npm config set` and `npm login`
# won't work; change settings here). The registry token is a secret: npm fills
# in ${GHE_NPM_TOKEN} from the environment, which secrets.nix exports from
# secrets/env.yaml.
{
  flake.modules.homeManager.npm =
    { pkgs, ... }:
    {
      programs.npm = {
        enable = true;
        package = pkgs.nodejs_24;
        settings = {
          "@engineering:registry" = "https://npm.leadforensics.ghe.com/Engineering";
          # A classic personal access token with read:packages. GitHub's npm
          # registry rejects gh's OAuth token. The "?" makes an unset variable an
          # empty string instead of a literal "${GHE_NPM_TOKEN}".
          "//npm.leadforensics.ghe.com/:_authToken" = "\${GHE_NPM_TOKEN?}";
        };
      };
    };
}
