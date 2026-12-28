"""Select only listed packages. Run from the repository root after checkout."""

import json
import os
import re
import subprocess
import sys
from pathlib import Path

manifest = Path(".github/packages.json")
runners = {"x86_64-linux": "ubuntu-24.04", "aarch64-linux": "ubuntu-24.04-arm"}


def git(*args):
    return subprocess.check_output(["git", *args], text=True).rstrip("\n")


packages = json.loads(manifest.read_text())
requested = os.getenv("PACKAGE", "")
before = os.getenv("BEFORE", "")
if requested and requested not in packages:
    sys.exit(f"Unknown package: {requested}")

# Manual runs and new branches have no previous revision to compare.
compare = bool(before.strip("0"))
if compare:
    changed = git("diff", "--no-renames", "--name-only", "-z", before, "HEAD")
    paths = {Path(p) for p in changed.split("\0") if p}
    previous = packages
    if manifest in paths:
        previous = {}
        if git("ls-tree", before, str(manifest)):
            previous = json.loads(git("show", f"{before}:{manifest}"))

cache = []
for name, config in packages.items():
    if not re.fullmatch(r"[a-z0-9][a-z0-9+_-]+", name):
        sys.exit(f"Invalid package name: {name}")
    if requested and name != requested:
        continue
    directory = Path("pkgs/by-name") / name[:2] / name
    if compare and previous.get(name) == config:
        # Nested modules and README changes do not affect the built outputs.
        if not any(p.parent == directory and p.suffix == ".nix" for p in paths):
            continue
    for system in config["systems"]:
        cache.append({"package": name, "system": system, "runner": runners[system]})

print("cache=" + json.dumps(cache, separators=(",", ":")))
