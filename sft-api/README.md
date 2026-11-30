# Sim Flights Tracker API

Spring Boot API behind the Sim Flights Tracker app and www.simflightstracker.com. It collects live flight and controller data from VATSIM and IVAO, keeps it in memory, and serves it to the app. It also serves airport, airline, aircraft, METAR and event data, the VATSIM sign-in flow, push token registration, feature requests, and the website.

Full documentation, with architecture and flow diagrams, is in [docs](docs/README.md).

## How it works

### Background jobs

`SftSchedules` runs these on a pool of 3 threads (`spring.task.scheduling.pool.size`), so a slow job doesn't delay the others:

| Job | Every | What it does |
|---|---|---|
| `refreshVatsimLiveData` | 20 s | Fetches the VATSIM feed and transceivers into `VatsimLiveDataCache` |
| `refreshIvaoLiveData` | 20 s | Fetches IVAO flights and controllers into `IvaoLiveDataCache` |
| `generatePaths` | 22 s | Adds a position to the track of each online flight, and removes tracks of flights that left |

If a refresh fails, the previous data stays in the cache.

### Live data responses

`/live-data` (both networks) and `/api/v2/vatsim/transceivers` are built once per refresh, not once per request. `LiveDataResponseCache` keeps the JSON and a gzipped copy, and rebuilds them when the cached data is a new object. Clients that send `Accept-Encoding: gzip` get the gzipped copy.

### Flight tracks

`TrackUpdaterService` serves tracks from memory. Mongo (`flight_tracks_vatsim`, `flight_tracks_ivao`) holds a copy for restarts, and every new point is still saved there.

- A flight first seen after startup has its whole track in memory, so it never reads Mongo.
- A flight already online at startup gets its earlier points from Mongo the first time its track is requested. If that read fails, the app gets the points in memory and the read is tried again on the next request.
- Before the first `generatePaths` run after a start, track requests read Mongo directly.
- The first `generatePaths` run after a start removes all offline callsigns with a `$nin` query. After that, only callsigns that just left are removed.
- A callsign that disappears from the feed loses its track, even after a short disconnect.

Tracks in memory assume **one API replica**. Each extra pod would hold its own copy.

### Other caching

`CacheConfig` sets up in-memory Caffeine caches, used through `@Cacheable`. Failed calls are not cached.

| Data | Kept for |
|---|---|
| Airlines, airports, aircraft | 24 hours |
| Airport search | 1 hour |
| VATSIM and IVAO events and event details | 5 minutes |
| METAR | 2 minutes |

Edits to airline or airport data in Mongo can take up to 24 hours to appear, or until the pod restarts.

### Compression

JSON responses over 2 KB are gzipped by Tomcat (`server.compression`) for clients that ask for it. Responses from `LiveDataResponseCache` are already compressed.

### App Check

`AppCheckInterceptor` requires a valid Firebase App Check token in the `Authorization` header on every path except those excluded in `WebMvcConfig`. It verifies the signature with Google's public keys, which are downloaded once and cached for 12 hours.

**Any new public file must go under `/assets/`, or be added to the exclusions in `WebMvcConfig`, or it answers 401.** `APP_CHECK_OFF=true` turns the check off for local development.

### Website

The site is served from `src/main/resources/static`:

- `index.html`: the landing page. Its live numbers come from `/api/v2/stats`.
- `privacy.html` and `terms.html`: the legal pages. Both use `assets/site/legal.css`. Update them when the data the app or API collects changes.
- `assets/site/`: images, store badges and the legal stylesheet.

### Access logs

`AccessLogConfig` writes one nginx-style line per request to stdout:

```
203.0.113.9 - - [01/Nov/2026:19:14:42 +0000] "POST /api/v2/vatsim/live-data HTTP/1.1" 200 103382 "-" "Dart/3.13 (dart:io)" "203.0.113.9, 172.70.1.1" 45ms
```

The fields are client, time, request, status, bytes sent, referer, user agent, X-Forwarded-For and duration.

- The client is `CF-Connecting-IP`, or the connection address if that header is missing. Requests from inside the cluster, like the notifications service (user agent `node`), show a pod IP.
- Bytes are what was actually sent, after compression.
- Sign-in IDs in `/user/details/` and `/user/logout/`, and `code` and `state` query values, are masked as `***`.

The logs contain IP addresses. The privacy policy says server logs are kept for a short time, so keep it in mind if you add log storage.

### Data in Mongo

| Collection | Contents | Cleanup |
|---|---|---|
| `flight_tracks_vatsim`, `flight_tracks_ivao` | Copy of live tracks | Removed when a flight goes offline |
| `auth` | VATSIM sign-in tokens | Removed on sign-out, or when an expired sign-in is next used |
| `firebase_device_tokens`, `firebase_device_tokens_stale` | Push tokens | None |
| `suggestions` | Feature requests | None |
| `airports`, `airlines` | Reference data | Not applicable |

## Running locally

Requirements: Java 17 or newer, MongoDB, and Maven (or the included `./mvnw`).

Set the values in `environment.example.sh`:

- `MONGO_USER`, `MONGO_PASS`, `MONGO_HOST`, `MONGO_DB`
- `IVAO_CID`, `IVAO_CST`
- `VATSIM_CID`, `VATSIM_CST`, `VATSIM_AUTH_SERVER`, `AUTH_REDIRECT_URL`
- `FIREBASE_PROJECT_NAME`
- `APP_CHECK_OFF`, `SERVER_PORT`

Then build and run:

```sh
./mvnw clean package -DskipTests
java -jar target/simflightstracker-*.jar
```

VATSIM live data needs no credentials. Without real IVAO credentials, IVAO data stays empty, IVAO live data answers 400, and so does `/api/v2/stats`.

## Tests

```sh
./mvnw test -Dtest='AppCheckInterceptorTest,TrackUpdaterServiceTest,LiveDataResponseCacheTest,AccessLogConfigTest,TrackerMapperTest'
```

Plain `./mvnw test` also runs `contextLoads`, which starts the whole application and so needs the environment above.

## Deploying

Production runs on Kubernetes, from images built by hand:

```sh
./mvnw clean package -DskipTests
docker build --build-arg APP_VERSION=<pom version> -t $IMAGE_NAME/sim-flights-tracker:vYY.MM.N .
docker push $IMAGE_NAME/sim-flights-tracker:vYY.MM.N
```

`APP_VERSION` must match the version in `pom.xml`, because the `Dockerfile` copies `target/simflightstracker-${APP_VERSION}.jar`.

Then set the new tag in `sim-flights-tracker/sim-flights-tracker.yaml` in the k8s repo and push it. Argo CD rolls it out. To roll back, set the previous tag.

The pod has a `mongo-ssh-tunnel` sidecar that opens an SSH tunnel to the VPS running MongoDB, so the API connects to `127.0.0.1:27017`. Large reads over the tunnel are slow, which is why tracks are served from memory. Traffic reaches the API through Cloudflare.

GitHub Actions in the monorepo root (`.github/workflows/images.yml`) can build and push the image instead, run by hand with the tag.

## API overview

| Path | Purpose |
|---|---|
| `/api/v2/stats` | Pilot and controller counts (public, used by the landing page) |
| `/api/v2/vatsim/*` | Live data, flights, tracks, ATC, METAR, events, transceivers, member history, sign-in |
| `/api/v2/ivao/*` | Live data, flights, tracks, ATC, events |
| `/api/v2/airport/*`, `/api/v2/airline/*`, `/api/v2/aircraft/*` | Reference data |
| `/api/v2/messaging/token/*` | Push token registration and updates |
| `/api/v2/suggestions` | Feature requests |
| `/oauth/callback` | VATSIM sign-in redirect |

Unknown flights, controllers and airlines answer 200 with an empty result, and the app relies on that for flights that have gone offline.

## Project layout

- `api/v2/controller`, `filter`, `interceptor`, `model`: the HTTP layer
- `config`: App Check exclusions, caches, access log, REST clients, `sft` properties
- `tracker/schedule/SftSchedules`: background jobs
- `tracker/component`: live data caches and `LiveDataResponseCache`
- `tracker/service`: business logic, including `TrackUpdaterService`
- `tracker/adapter`, `external`, `http`: VATSIM and IVAO clients and models
- `tracker/repository`: Mongo repositories

Configuration is bound under the `sft` prefix through `ApplicationConfigProperties`.
