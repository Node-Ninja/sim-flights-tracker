#!/usr/bin/env bash
# Downloads the latest OpenFreeMap planet MBTiles (OpenMapTiles schema,
# ~103 GB) next to the current one, then swaps it in and restarts the tile
# server. Safe to run from cron weekly. Needs ~2x the file size free while
# downloading, unless KEEP_OLD=0 and you accept downtime.
set -euo pipefail
cd "$(dirname "$0")"
source ./.env
DIR=${TILES_DIR:-/mnt/tiles}
LATEST=$(curl -fsS https://btrfs.openfreemap.com/files.txt \
  | grep -E '^areas/planet/[0-9_]+pt/tiles\.mbtiles$' | sort | tail -1)
[ -n "$LATEST" ] || { echo "no planet build found"; exit 1; }
VERSION=$(cut -d/ -f3 <<<"$LATEST")
if [ -f "$DIR/.version" ] && [ "$(cat "$DIR/.version")" = "$VERSION" ]; then
  echo "already on $VERSION"; exit 0
fi
echo "downloading $VERSION"
curl -fL --retry 5 -C - -o "$DIR/planet.mbtiles.part" "https://btrfs.openfreemap.com/$LATEST"
mv "$DIR/planet.mbtiles.part" "$DIR/planet.mbtiles"
echo "$VERSION" > "$DIR/.version"
docker compose restart tiles
echo "now serving $VERSION"
