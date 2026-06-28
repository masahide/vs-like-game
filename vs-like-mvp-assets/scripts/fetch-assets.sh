#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RAW="$ROOT/public/assets/raw"
mkdir -p "$RAW"

fetch_zip() {
  local name="$1"
  local url="$2"
  local zip="$RAW/$name.zip"
  local dir="$RAW/$name"

  echo "Downloading $name"
  curl -L --fail --retry 3 --retry-delay 2 -o "$zip" "$url"
  rm -rf "$dir"
  mkdir -p "$dir"
  unzip -q "$zip" -d "$dir"
  echo "Extracted to $dir"
}

fetch_zip "kenney_tiny_dungeon" "https://kenney.nl/media/pages/assets/tiny-dungeon/f8422efb44-1674742415/kenney_tiny-dungeon.zip"
fetch_zip "kenney_particle_pack" "https://www.kenney.nl/media/pages/assets/particle-pack/f8fe0f8cb8-1677578741/kenney_particle-pack.zip"
fetch_zip "game_icons_svg" "https://game-icons.net/archives/ffffff/transparent/game-icons.net.svg.zip"

echo "Done. Review asset-map.tsv and copy selected files into public/assets/<category>."
