#!/usr/bin/env python3
"""Refresh releases.json from Discord's Phoenix desktop manifest.

Runs as part of `passthru.updateScript`, so `nix-update -u --flake
discord-phoenix` (or `... discord-phoenix.unwrapped`) picks up new versions.
The patcher pin in ./patcher.nix is handled by nix-update itself. Can also be
run by hand from the repository root:

    python3 pkgs/discord-phoenix/update.py [releases.json]
"""

import json
import sys
import urllib.request
from base64 import b64encode
from pathlib import Path

MANIFEST = "https://updates.discord.com/distributions/phoenix/manifests/latest"
PAIRS = ("linux-x64", "linux-arm64", "osx-x64", "osx-arm64")
RELEASES = Path("pkgs/discord-phoenix/releases.json")


def fetch(pair: str) -> dict[str, str]:
    platform, arch = pair.split("-")
    url = f"{MANIFEST}?platform={platform}&arch={arch}&channel=development"
    request = urllib.request.Request(url, headers={"User-Agent": "discord-phoenix-nix-update"})
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            full = json.load(response)["full"]
        version = ".".join(map(str, full["host_version"]))
        digest = bytes.fromhex(full["package_sha256"])
        if len(digest) != 32:
            raise ValueError("unexpected package_sha256")
    except (OSError, KeyError, TypeError, ValueError) as error:
        raise SystemExit(f"{pair}: bad manifest response: {error}") from error
    return {"version": version, "hash": "sha256-" + b64encode(digest).decode()}


def main() -> int:
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else RELEASES
    if not path.is_file():
        raise SystemExit(f"{path}: not found, run from the repository root")

    releases = {pair: fetch(pair) for pair in PAIRS}
    content = json.dumps(releases, indent=2) + "\n"
    if path.read_text() == content:
        print(f"{path}: already up to date")
        return 0

    path.write_text(content)
    for pair, release in releases.items():
        print(f"{pair}: {release['version']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
