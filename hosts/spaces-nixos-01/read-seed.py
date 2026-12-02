"""Import the two identity fields emitted by Cua's local QEMU provider."""
from pathlib import Path

import yaml

seed = yaml.safe_load(Path("/run/cua-seed/user-data").read_text())
token = next(f["content"] for f in seed["write_files"] if f["path"] == "/etc/cua/env-token")
if not token.strip():
    raise ValueError("Cua seed has no Space token")

runtime = Path("/run/cua")
runtime.mkdir(mode=0o711, exist_ok=True)
runtime.chmod(0o711)
(runtime / "env-token").write_text(token.strip())

keys = next(
    u["ssh_authorized_keys"] for u in seed["users"]
    if isinstance(u, dict) and u.get("name") == "cua"
)
directory = Path("/run/cua-ssh")
directory.mkdir(exist_ok=True)
directory.chmod(0o755)
authorized = directory / "rodat"
authorized.write_text("".join(key.strip() + "\n" for key in keys))
authorized.chmod(0o644)
