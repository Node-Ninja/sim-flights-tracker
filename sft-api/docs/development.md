# Development

## Requirements

- Java 17 or newer
- MongoDB
- Maven, or the included `./mvnw`

## Running locally

A throwaway database:

```sh
docker run -d --name sft-mongo -p 127.0.0.1:27017:27017 \
  -e MONGO_INITDB_ROOT_USERNAME=dev -e MONGO_INITDB_ROOT_PASSWORD=dev mongo:7
```

The settings, with App Check off:

```sh
export MONGO_USER=dev MONGO_PASS=dev MONGO_HOST=127.0.0.1:27017
export MONGO_DB='simflightstracker?authSource=admin'
export IVAO_CID=x IVAO_CST=x VATSIM_CID=x VATSIM_CST=x
export VATSIM_AUTH_SERVER=https://auth.vatsim.net AUTH_REDIRECT_URL=http://localhost/x
export FIREBASE_PROJECT_NAME=x APP_CHECK_OFF=true SERVER_PORT=8080
```

Then:

```sh
./mvnw clean package -DskipTests
java -jar target/simflightstracker-*.jar
```

Wait about 30 seconds for the first refresh, then try it:

```sh
curl -X POST -H 'Accept-Encoding: gzip' -o /dev/null -w '%{http_code} %{size_download} bytes\n' \
  http://localhost:8080/api/v2/vatsim/live-data
```

With placeholder IVAO values, VATSIM works, but IVAO data stays empty. IVAO live data and `/api/v2/stats` answer 400, and authentication errors appear in the logs. Sign-in needs real VATSIM credentials.

## Tests

```sh
./mvnw test -Dtest='AppCheckInterceptorTest,TrackUpdaterServiceTest,LiveDataResponseCacheTest,AccessLogConfigTest,TrackerMapperTest'
```

| Test | Covers |
|---|---|
| `AppCheckInterceptorTest` | Keys downloaded once, bad tokens rejected, using a local key server and real signatures |
| `TrackUpdaterServiceTest` | Restoring from MongoDB, MongoDB failures, removing stale tracks |
| `LiveDataResponseCacheTest` | One build per refresh, gzip handling |
| `AccessLogConfigTest` | Client IP choice, masking of secrets |
| `TrackerMapperTest` | Mapping network data to API models |

Plain `./mvnw test` also runs `contextLoads`, which starts the whole application and needs the settings above. Error lines in test output, like `tunnel down`, are expected, because those tests cause failures on purpose.

## Common changes

### Adding a public file

Put it under `src/main/resources/static/assets/`. Anywhere else, it answers 401 unless you add it to `WebMvcConfig`.

### Adding an endpoint

1. Add it to a controller and service. It needs App Check automatically.
2. If it's public, add it to `WebMvcConfig`.
3. If it includes secrets in the URL, add masking to `AccessLogConfig`.
4. Add it to the [API reference](api-reference.md).

### Caching a new call

1. Add a name and duration to `CacheConfig`.
2. Add `@Cacheable(CacheConfig.NAME)` to a public service method.
3. Call it from another class, because Spring's caching doesn't apply to calls within the same class.

Failed calls aren't cached if they throw. Results that are empty are cached.

### Changing what's collected

Update `privacy.html`, and the [data model](data-model.md), whenever personal data or how long it's kept changes.

### Compatibility

Changes must not require an app update. Keep paths, methods, field names and the empty 200 for unknown flights the same. Older app versions are still in use too.

## Editing these docs

The diagrams use Mermaid, and [mermaid.live](https://mermaid.live/) is handy for previewing changes.
