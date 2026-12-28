#!/usr/bin/env bash
set -euo pipefail

# The downstream flake makes nix-packages follow its own Nixpkgs. Read only
# that lock entry, never evaluate the downstream system or its other inputs.
locked=${NIXPKGS_LOCK:-}
if [[ -z $locked ]]; then
  locked=$(gh api -H 'Accept: application/vnd.github.raw+json' \
    'repos/Mooling0602/dms-starter/contents/flake.lock?ref=refactor%21' |
    jq -ce '.nodes as $n | $n[$n[.root].inputs.nixpkgs].locked')
fi

# Restrict overrides to one immutable official release and its NAR hash.
ref=$(jq -ers '
  if length != 1 then error("Expected one locked object") else .[0] end
  | if .type == "tarball" and
       (.url | test("^https://releases[.]nixos[.]org/nixos/unstable/nixos-[0-9a-z.]+/nixexprs[.]tar[.]zst\\z")) and
       (.narHash | test("^sha256-[a-zA-Z0-9+/]{43}=\\z"))
    then "tarball+\(.url)?narHash=\(.narHash | @uri)"
    else error("Expected a locked nixos-unstable release tarball with narHash") end
' <<< "$locked")
echo "ref=$ref" >> "$GITHUB_OUTPUT"
echo "Nixpkgs: $ref" | tee -a "$GITHUB_STEP_SUMMARY"
