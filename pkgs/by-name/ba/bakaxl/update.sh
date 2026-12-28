#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 [[-f|--force] VERSION]" >&2
  exit 1
}

force=false
case "$#" in
  0) release=latest ;;
  1|2)
    if [[ $# == 2 ]]; then
      [[ "$1" == -f || "$1" == --force ]] || usage
      force=true
      shift
    fi
    [[ "$1" =~ ^[0-9]+([.][0-9]+)+$ ]] || usage
    release="tags/$1"
    ;;
  *) usage ;;
esac

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
repo="BakaXL-Launcher/BakaXL"
metadata="$(gh api "repos/$repo/releases/$release")"
version="$(jq -er '.tag_name | select(test("^[0-9]+([.][0-9]+)+$"))' <<< "$metadata")"
asset="bakaxl-$version-linux-x86_64.deb"
digest="$(jq -r --arg name "$asset" '.assets[] | select(.name == $name) | .digest' <<< "$metadata")"
if [[ ! "$digest" =~ ^sha256:[0-9a-f]{64}$ ]]; then
  echo "Missing SHA256 for $asset" >&2
  exit 1
fi

nix_cmd=(nix --extra-experimental-features nix-command)
hash="$("${nix_cmd[@]}" hash convert --hash-algo sha256 --to sri "${digest#sha256:}")"
current_version="$(sed -n 's/^  version = "\(.*\)";$/\1/p' package.nix)"
current_hash="$(sed -n 's/^      hash = "\(.*\)";$/\1/p' package.nix)"
if [[ -z "$current_version" || -z "$current_hash" ]] ||
  ! grep -qE '^Current version: [0-9.]+[.]$' README.md ||
  ! grep -qE '^当前版本：[0-9.]+。$' README_zh_CN.md; then
  echo "Unexpected package or README format" >&2
  exit 1
fi

if [[ "$force" == false && "$version" == "$current_version" ]]; then
  if [[ "$hash" != "$current_hash" ]]; then
    echo "Upstream digest changed for $asset. Review it before using --force." >&2
    exit 1
  fi
  echo "bakaxl is already at $version"
  exit 0
fi

# Verify the actual download before changing any tracked file.
url="https://github.com/$repo/releases/download/$version/$asset"
"${nix_cmd[@]}" store prefetch-file --expected-hash "$hash" "$url" >/dev/null

sed -i -E \
  -e "s|^  version = .*|  version = \"$version\";|" \
  -e "s|^      hash = .*|      hash = \"$hash\";|" package.nix
sed -i -E "s|^Current version: .*|Current version: $version.|" README.md
sed -i -E "s|^当前版本：.*|当前版本：$version。|" README_zh_CN.md
echo "Updated bakaxl to $version ($hash)"
