{ config, lib, pkgs, ... }:

# Anthropic Workload Identity Federation with Google identities.
# Each Anthropic account federates its own Google service account in the
# default-rodat project. A user timer impersonates each one and writes a
# Google-signed ID token (aud https://api.anthropic.com) to its token file.
# Anthropic exchanges that token for a short-lived access token, so no API key
# is stored. Google ID tokens last ~1h, and the SDK rereads the file on every
# exchange, so the timer rewrites them well before expiry.
#
# `claude` stays on the claude.ai subscription (/login). `claude-<name>` (or the
# account's `alias`) layers
# ~/.claude/settings-wif-<name>.json on top via --settings; its federation env
# vars rank above /login, so that session uses WIF. claude.ai connectors and
# /schedule are unavailable there.
let
  # IDs come from Claude Console > Workload identity > Connect workload >
  # Google Cloud. While ruleId is null, no settings file or alias is created.
  # Leave the wizard's Project ID blank: the Google tokens carry no project claim.
  accounts = {
    primary = {
      serviceAccount = "claude-primary@default-rodat.iam.gserviceaccount.com";
      ruleId = "fdrl_011ECiQP8dk4EFdjWBncNimR";
      organizationId = "32bfda15-359f-4550-a3d2-7c89550e5b99";
      serviceAccountId = "svac_01EkyTw2KazSex2DxJJs1mxF";
      workspaceId = "wrkspc_01EDdqfUgK4RbHPRPKiqnd8s";
    };
    dogsittingmanchester = {
      alias = "claude-dsm";
      serviceAccount = "claude-dogsittingmanchester@default-rodat.iam.gserviceaccount.com";
      ruleId = "fdrl_012g2jreGrhoCnFc1TEFYaWM";
      organizationId = "be8f73f4-7991-4259-946d-4016f4cdaa06";
      serviceAccountId = "svac_01LrPNR54CmaAy3Q88CgUDUj";
      workspaceId = "wrkspc_01N8StbM9q1tvm39kYvV9Scu";
    };
  };

  tokenDir = "${config.xdg.configHome}/anthropic";
  tokenFile = name: "${tokenDir}/gcp-identity-token-${name}";
  configured = lib.filterAttrs (_: a: a.ruleId != null) accounts;

  refresh = pkgs.writeShellScript "refresh-anthropic-identity-tokens" ''
    set -uo pipefail
    umask 077
    mkdir -p ${lib.escapeShellArg tokenDir}
    status=0
    ${lib.concatStrings (lib.mapAttrsToList (name: a: ''
      tmp=$(mktemp ${lib.escapeShellArg tokenDir}/.gcp-identity-token.XXXXXX)
      if ${pkgs.google-cloud-sdk}/bin/gcloud auth print-identity-token \
          --impersonate-service-account=${a.serviceAccount} \
          --audiences=https://api.anthropic.com \
          --include-email \
          --verbosity=error > "$tmp"; then
        mv "$tmp" ${lib.escapeShellArg (tokenFile name)}
      else
        echo "failed to refresh the ${name} token" >&2
        rm -f "$tmp"
        status=1
      fi
    '') accounts)}
    exit $status
  '';
in
{
  systemd.user.services.anthropic-identity-token = {
    Unit.Description = "Refresh Google identity tokens for Anthropic WIF";
    Service = {
      Type = "oneshot";
      ExecStart = "${refresh}";
      # User services don't get the session variables from modules/zscaler.
      Environment = lib.optional config.zscaler.enable "CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE=${config.zscaler.caBundle}";
    };
  };

  systemd.user.timers.anthropic-identity-token = {
    Unit.Description = "Refresh Google identity tokens for Anthropic WIF";
    Timer = {
      OnStartupSec = "5s";
      # Wall-clock schedule so it still fires promptly after the host sleeps.
      OnCalendar = "*:0/20";
    };
    Install.WantedBy = [ "timers.target" ];
  };

  home.file = lib.mapAttrs' (name: a:
    lib.nameValuePair ".claude/settings-wif-${name}.json" {
      text = builtins.toJSON {
        env = {
          ANTHROPIC_FEDERATION_RULE_ID = a.ruleId;
          ANTHROPIC_ORGANIZATION_ID = a.organizationId;
          ANTHROPIC_SERVICE_ACCOUNT_ID = a.serviceAccountId;
          ANTHROPIC_IDENTITY_TOKEN_FILE = tokenFile name;
        }
        // lib.optionalAttrs (a.workspaceId != null) {
          ANTHROPIC_WORKSPACE_ID = a.workspaceId;
        };
      };
    }
  ) configured;

  programs.bash.shellAliases = lib.mapAttrs' (name: a:
    lib.nameValuePair (a.alias or "claude-${name}") "claude --settings ~/.claude/settings-wif-${name}.json"
  ) configured;
}
