# Self-hosted map tiles

The app's map uses vector tiles in the **OpenMapTiles** schema. This folder serves them from
your own server, so there's no MapTiler bill or request limit.

- **Data:** [OpenFreeMap](https://openfreemap.org)'s weekly planet build (OpenStreetMap data,
  OpenMapTiles schema, about 103 GB as MBTiles). Commercial use is allowed. Attribution:
  "OpenFreeMap © OpenMapTiles © OpenStreetMap contributors" (the app shows it).
- **Serving:** `mbtileserver` reads the MBTiles file. Caddy adds HTTPS (Let's Encrypt), gzip and
  a week-long `Cache-Control`. Both containers are CPU- and memory-capped, so they can share a
  host with other services, such as the SFT database.

```
phone ──HTTPS──► Caddy :443 ──► mbtileserver :8000 ──► /mnt/tiles/planet.mbtiles
          /planet/{z}/{x}/{y}.pbf      /services/planet/tiles/{z}/{x}/{y}.pbf
```

## Requirements

- Docker with the Compose plugin.
- About **120 GB free** for the planet file, or about 230 GB to update without downtime (the new
  file downloads next to the old one). A Hetzner Volume mounted at `/mnt/tiles` keeps this off
  the system disk and away from the database's I/O.
- A DNS record for the tiles hostname (e.g. `tiles.simflightstracker.com`) pointing at the
  server, plus ports 80 and 443 open. If something else already uses 80/443 on the host, put
  this behind that proxy instead of running Caddy.

## Set up

```sh
# on the VPS
git clone https://github.com/Node-Ninja/sim-flights-tracker-app-v6-plus.git sft
cd sim-flights-tracker/sft-map-tiles
cp tiles.env.example .env          # set TILES_DOMAIN and TILES_DIR
sudo mkdir -p /mnt/tiles           # or mount the Hetzner Volume there
./update-tiles.sh                  # downloads the latest planet (~103 GB, takes a while)
docker compose up -d --build
curl -sI https://tiles.simflightstracker.com/planet/0/0/0.pbf   # expect HTTP/2 200
```

Keep the map current by updating weekly from cron:

```
0 4 * * 1  cd /home/<user>/sim-flights-tracker/sft-map-tiles && ./update-tiles.sh >> update.log 2>&1
```

## Point the app at it

Add this to the app's `.env.production` and build a new release:

```
MAP_TILES_URL=https://tiles.simflightstracker.com/planet/{z}/{x}/{y}.pbf
```

Without `MAP_TILES_URL` the app falls back to MapTiler (`MAPTILER_KEY`).

## Optional: Cloudflare

Proxy the hostname through Cloudflare (orange cloud). Tiles are cacheable for a week, so
repeat requests are answered at the edge and never reach the VPS.
