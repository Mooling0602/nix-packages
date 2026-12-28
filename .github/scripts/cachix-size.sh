#!/usr/bin/env bash
set -euo pipefail

# Query hashes only. Compress missing NARs locally without keeping archives.
out=${1:?Expected a store path}
paths=$(nix path-info --offline --recursive "$out" | jq -Rn '
  [inputs | {key: capture("^/nix/store/(?<hash>[0-9a-z]{32})-").hash, value: .}] | from_entries')
missing=$(jq 'keys' <<< "$paths" | curl --fail --silent --show-error --retry 2 \
  --max-time 30 --json @- https://app.cachix.org/api/v1/cache/mooling/narinfo)
entries=$(jq -er --argjson paths "$paths" '
  if type == "array" and length == (unique | length) and all(.[]; $paths[.] != null)
  then map($paths[.]) | join("\n") else error("Invalid Cachix response") end
' <<< "$missing")

total=0
while IFS= read -r path; do
  [[ -n $path ]] || continue
  bytes=$(nix-store --dump "$path" | zstd -q -2 --single-thread -c | wc -c)
  total=$((total + bytes))
  echo "$bytes bytes: $path"
done <<< "$entries"

printf '\n%s: %s of %s runtime paths missing, estimated upload **%s MiB** (not billed storage).\n' \
  "$out" "$(jq length <<< "$missing")" "$(jq length <<< "$paths")" \
  "$(awk -v bytes="$total" 'BEGIN { printf "%.2f", bytes / 1048576 }')" | tee -a "$GITHUB_STEP_SUMMARY"
