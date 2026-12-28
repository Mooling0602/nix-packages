"""Refresh the tagged nightly and its fixed-output hashes without compiling the app."""

import re
import shutil
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

version, rev, force, commit_date = sys.argv[1:]
name = "clash-nyanpasu-nightly"
package = Path("package.nix")
readme = Path("README.md")
zh = Path("README_zh_CN.md")
original = {p: p.read_text() for p in (package, readme, zh)}
updated = original.copy()


def replace(path, pattern, value):
    text, count = re.subn(pattern, lambda m: m[1] + value, updated[path], flags=re.M)
    if count != 1:
        sys.exit(f"Error: expected one match for {pattern!r} in {path}, got {count}")
    updated[path] = text


def pin(field, value):
    replace(package, rf'^(  {field} = ")[^"]*";$', value + '";')


pin("version", version)
pin("rev", rev)
pin("commitDate", commit_date)
if updated == original and force == "false" and '= "";' not in updated[package]:
    print(f"{name} is already at {version} ({rev})")
    sys.exit(0)

replace(readme, r'^(Current version: ).+\.$', version + ".")
replace(zh, r'^(当前版本：).+。$', version + "。")

# Keep placeholder hashes outside the checkout until all four fetches succeed.
root = Path.cwd().parents[3]
with TemporaryDirectory(prefix="nyanpasu-") as tmp:
    work = Path(tmp)
    for file in ("flake.nix", "flake.lock"):
        shutil.copyfile(root / file, work / file)
    # Evaluate only the candidate, even before it is registered in the package index.
    (work / "default.nix").write_text(
        "{ pkgs }: { clash-nyanpasu-nightly = pkgs.callPackage ./package.nix { }; }\n"
    )
    shutil.copyfile("nyanpasu-service.nix", work / "nyanpasu-service.nix")

    nix = ["nix", "--extra-experimental-features", "nix-command flakes", "build",
           "--no-link", "--no-write-lock-file"]
    flake = f"path:{work}#{name}"
    for field, attr in [
        ("srcHash", "src"),
        ("pnpmHash", "pnpmDeps"),
        ("cargoHash", "cargoDeps.vendorStaging"),
        ("serviceCargoHash", "nyanpasu-service.cargoDeps.vendorStaging"),
    ]:
        print(f"Fetching {attr}...", flush=True)
        pin(field, "sha256-" + "A" * 43 + "=")
        (work / package).write_text(updated[package])
        result = subprocess.run([*nix, f"{flake}.{attr}"], stderr=subprocess.PIPE, text=True)
        hashes = re.findall(
            r"hash mismatch in fixed-output derivation '[^']+':\s+"
            r"specified:\s+sha256-A{43}=\s+got:\s+(sha256-[A-Za-z0-9+/]{43}=)",
            result.stderr,
        )
        if not result.returncode or len(hashes) != 1:
            sys.stderr.write(result.stderr)
            sys.exit(f"Error: could not determine hash for {attr}")
        pin(field, hashes[0])

if any(path.read_text() != text for path, text in original.items()):
    sys.exit("Error: package files changed during the update, not overwriting them")
for path, text in updated.items():
    if original[path] != text:
        path.write_text(text)
print(f"Updated {name} to {version} ({rev}); full build pending")
