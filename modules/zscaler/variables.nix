# Environment variables that point tools with their own CA roots at the system
# bundle, which must include the Zscaler root. Shared by nixos.nix and home.nix.
caBundle: {
  # Node/Bun ignore the system store unless pointed at it.
  NODE_EXTRA_CA_CERTS = caBundle;
  # uv uses bundled Mozilla roots unless told to use the system store.
  UV_SYSTEM_CERTS = "1";
  # gcloud uses its own bundled roots unless given a CA file.
  CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE = caBundle;
}
