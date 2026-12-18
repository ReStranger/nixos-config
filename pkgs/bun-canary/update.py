import json
import re
import tempfile
import urllib.request
import zipfile
from base64 import b64encode
from pathlib import Path

NIX = Path("pkgs/bun-canary/default.nix")
if not NIX.is_file():
    NIX = Path(__file__).resolve().parent / "default.nix"
DIST = "https://github.com/oven-sh/bun/releases/download/canary"
ASSETS = {
    "aarch64-darwin": "bun-darwin-aarch64.zip",
    "aarch64-linux": "bun-linux-aarch64.zip",
    "x86_64-linux": "bun-linux-x64.zip",
}
# `bun --revision` prints "<package.json version>+<sha[0:9]>" and the same string
# is embedded verbatim in the binary.
VERSION_RE = re.compile(rb"\d+\.\d+\.\d+-canary\.\d+\+[0-9a-f]{9}")


def sub(pattern: str, repl: str, text: str) -> str:
    out, n = re.subn(pattern, repl, text, count=1)
    if n != 1:
        raise SystemExit(f"pattern not found: {pattern}")
    return out


def artifact_version() -> str:
    """The rolling `canary` release body is updated independently from its
    uploaded assets, so only the artifact itself knows what it reports."""
    with tempfile.TemporaryDirectory() as tmp:
        archive = Path(tmp, "bun.zip")
        with urllib.request.urlopen(f"{DIST}/{ASSETS['x86_64-linux']}", timeout=600) as r:
            archive.write_bytes(r.read())
        binary = zipfile.ZipFile(archive).read("bun-linux-x64/bun")

    found = set(VERSION_RE.findall(binary))
    if len(found) != 1:
        raise SystemExit(f"expected exactly one revision, found {sorted(found)}")
    return found.pop().decode()


release = json.load(
    urllib.request.urlopen(
        "https://api.github.com/repos/oven-sh/bun/releases/tags/canary", timeout=60
    )
)
digests = {a["name"]: a["digest"].removeprefix("sha256:") for a in release["assets"]}

version = artifact_version()
original = NIX.read_text()
text = sub(r'(version = ")[^"]*(")', rf"\g<1>{version}\g<2>", original)
for system, asset in ASSETS.items():
    sri = "sha256-" + b64encode(bytes.fromhex(digests[asset])).decode()
    text = sub(rf'("{system}" = fetchurl \{{[^}}]*?hash = ")[^"]*(")', rf"\g<1>{sri}\g<2>", text)

if text != original:
    NIX.write_text(text)
    print(f"bun-canary: {version}")
