#!/usr/bin/env bash
set -euo pipefail

force=false
case $# in
  0) ;;
  1) [[ $1 == -f || $1 == --force ]] && force=true ;;
esac
if (( $# > 0 )) && [[ $force == false ]]; then
  echo "Usage: $0 [-f|--force]" >&2
  exit 1
fi

cd "$(dirname "${BASH_SOURCE[0]}")"
repo=repos/libnyanpasu/clash-nyanpasu
# Resolve the moving tag once. Read all other metadata from that immutable commit.
commit="$(gh api "$repo/commits/refs/tags/pre-release" --jq '[.sha, .commit.committer.date] | @tsv')"
read -r rev commit_date <<< "$commit"
if [[ ! $rev =~ ^[0-9a-f]{40}$ || ! $commit_date =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]]; then
  echo "Error: invalid pre-release commit" >&2
  exit 1
fi
base="$(gh api "$repo/contents/backend/tauri/overrides/nightly.conf.json?ref=$rev" \
  --jq '.content | @base64d | fromjson | .version')"
if [[ ! $base =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Error: invalid nightly base version: $base" >&2
  exit 1
fi
timestamp="${commit_date//[^0-9]/}"
version="$base-alpha.$timestamp.g${rev:0:7}"
exec python3 update.py "$version" "$rev" "$force" "$commit_date"
