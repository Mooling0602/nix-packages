#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 [version] | $0 -f|--force <version>" >&2
  exit 1
}

repo=libnyanpasu/clash-nyanpasu
force=false
case $# in
  0) version="$(gh api "repos/$repo/releases/latest" --jq .tag_name)" ;;
  1) version="$1" ;;
  2)
    [[ $1 == -f || $1 == --force ]] || usage
    force=true
    version="$2"
    ;;
  *) usage ;;
esac
version="${version#v}"
[[ $version =~ ^[0-9]+(\.[0-9]+)+([-+][0-9A-Za-z.-]+)?$ ]] || usage
rev="$(gh api "repos/$repo/commits/refs/tags/v$version" --jq .sha)"
if [[ ! $rev =~ ^[0-9a-f]{40}$ ]]; then
  echo "Error: invalid commit for v$version" >&2
  exit 1
fi

cd "$(dirname "${BASH_SOURCE[0]}")"
python3 - "$version" "$rev" "$force" <<'PY'
import re
import shutil
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

version, rev, force = sys.argv[1:]
package = Path("package.nix")
service = Path("nyanpasu-service.nix")
readme = Path("README.md")
zh = Path("README_zh_CN.md")
original = {p: p.read_text() for p in (package, service, readme, zh)}
updated = original.copy()


def replace(path, pattern, value):
    text, count = re.subn(pattern, lambda m: m[1] + value, updated[path], flags=re.M)
    if count != 1:
        sys.exit(f"Error: expected one match for {pattern!r} in {path}, got {count}")
    updated[path] = text


replace(package, r'^(  version = ")[^"]+', version)
replace(package, r'^(    rev = ")[0-9a-f]{40}', rev)
if updated == original and force == "false":
    print(f"clash-nyanpasu is already at {version} ({rev})")
    sys.exit(0)

replace(readme, r'^(Current version: ).+\.$', version + ".")
replace(zh, r'^(当前版本：).+。$', version + "。")

# Build each fixed output separately. Never take a hash from an unrelated
# dependency, or leave a fake hash in the working tree after a failed build.
root = Path.cwd().parents[3]
with TemporaryDirectory(prefix="nyanpasu-") as tmp:
    work = Path(tmp)
    for name in ("flake.nix", "flake.lock", "default.nix"):
        shutil.copyfile(root / name, work / name)
    target = work / Path.cwd().relative_to(root)
    target.mkdir(parents=True)
    for path in (package, service):
        (target / path).write_text(updated[path])

    nix = ["nix", "--extra-experimental-features", "nix-command flakes", "build",
           "--no-link", "--no-write-lock-file"]
    flake = f"path:{work}#clash-nyanpasu"
    for path, attr, prefix in [
        (package, "src", r"  src = fetchFromGitHub \{[^}]*?\n    hash"),
        (package, "pnpmDeps", r"  pnpmDeps = fetchPnpmDeps \{[^}]*?\n    hash"),
        (package, "cargoDeps.vendorStaging", "  cargoHash"),
        (service, "nyanpasu-service.cargoDeps.vendorStaging", "  cargoHash"),
    ]:
        print(f"Fetching {attr}...", flush=True)
        replace(path, rf'^({prefix} = )"[^"]+";', 'lib.fakeHash;')
        (target / path).write_text(updated[path])
        result = subprocess.run([*nix, f"{flake}.{attr}"], stderr=subprocess.PIPE, text=True)
        hashes = re.findall(
            r"hash mismatch in fixed-output derivation '[^']+':\s+"
            r"specified:\s+sha256-A{43}=\s+got:\s+(sha256-[A-Za-z0-9+/]{43}=)",
            result.stderr,
        )
        if not result.returncode or len(hashes) != 1:
            sys.stderr.write(result.stderr)
            sys.exit(f"Error: could not determine hash for {attr}")
        replace(path, rf'^({prefix} = )lib\.fakeHash;', f'"{hashes[0]}";')
        (target / path).write_text(updated[path])

    subprocess.run([*nix, flake], check=True)

if any(path.read_text() != text for path, text in original.items()):
    sys.exit("Error: package files changed during the build, not overwriting them")
for path, text in updated.items():
    if original[path] != text:
        path.write_text(text)
print(f"Verified clash-nyanpasu {version} ({rev})")
PY
