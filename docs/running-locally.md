# Running Sim Flights Tracker locally

This runs the whole stack on one computer: MongoDB, the API, the ATC alerts service and the app
in an Android emulator. You don't need any of the original accounts. The API and the app work
with free, keyless data sources; only push alerts and VATSIM sign-in need accounts of your own.

| Part | Needs | Optional extras |
|---|---|---|
| MongoDB | Docker | |
| `sft-api` | Java 17+ | IVAO API client (for IVAO data), VATSIM Connect client (for sign-in) |
| `sft-mobile` | Flutter 3.47.5 (newer releases fail `flutter analyze`), Android Studio or the Android SDK, an emulator | Your own Firebase project |
| `sft-messaging` | Node 24, a Firebase project of your own | |
| `sft-web` | Docker | |

Everything below runs from the repository root unless it says otherwise.

## 1. MongoDB

A throwaway database on 127.0.0.1:27017:

```sh
docker run -d --name sft-mongo -p 127.0.0.1:27017:27017 \
  -e MONGO_INITDB_ROOT_USERNAME=dev -e MONGO_INITDB_ROOT_PASSWORD=dev mongo:7
```

Stop it with `docker rm -f sft-mongo`. Its data goes with it.

## 2. The API

```sh
cd sft-api
export MONGO_USER=dev MONGO_PASS=dev MONGO_HOST=127.0.0.1:27017
export MONGO_DB='simflightstracker?authSource=admin'
export IVAO_CID=x IVAO_CST=x VATSIM_CID=x VATSIM_CST=x
export VATSIM_AUTH_SERVER=https://auth-dev.vatsim.net
export AUTH_REDIRECT_URL=http://10.0.2.2:8080/oauth/callback
export FIREBASE_PROJECT_NAME=x APP_CHECK_OFF=true SERVER_PORT=8080
./mvnw clean package -DskipTests
java -jar target/simflightstracker-*.jar
```

`APP_CHECK_OFF=true` lets the app and `curl` in without a Firebase App Check token. Never set it
on a public server.

After about 30 seconds the first VATSIM refresh is in:

```sh
curl -X POST -H 'Accept-Encoding: gzip' -o /dev/null -w '%{http_code} %{size_download} bytes\n' \
  http://localhost:8080/api/v2/vatsim/live-data
```

That should print `200` and tens of kilobytes. The landing page is at http://localhost:8080/.

With the placeholder `x` values, VATSIM works but IVAO stays empty, and the log shows
`Error fetching authentication token` for IVAO every 20 seconds. That's expected. For IVAO data,
ask IVAO for an API client and set `IVAO_CID` and `IVAO_CST`. For VATSIM sign-in, register a
client in the VATSIM Connect sandbox (auth-dev.vatsim.net) with the redirect above, and set
`VATSIM_CID` and `VATSIM_CST`.

More on the API, including tests and how it's put together: [sft-api/docs](../sft-api/docs/README.md).

## 3. The app

```sh
cd sft-mobile
cp .env.example .env.production
flutter pub get
flutter run
```

Start an Android emulator first (Android Studio's Device Manager, or `emulator -avd <name>`).
`.env.example` already points the app at your computer: from the emulator, `10.0.2.2` is the
host machine, so the app reaches the API on `http://10.0.2.2:8080`. Debug builds allow plain
HTTP for this (`android/app/src/debug/AndroidManifest.xml`); release builds don't.

On a real phone, use your computer's LAN address instead of `10.0.2.2`, and make sure the phone
can reach port 8080.

The map uses OpenFreeMap's free vector tiles, so no key is needed. Live flights, the map,
airports, controllers and events all work against the local API. Things that need accounts:

- **Firebase.** The app is built with the original Firebase project's client config
  (`lib/firebase_options.dart`, `android/app/google-services.json`). It still starts and works
  against your local API, because App Check is off there, but Analytics, Remote Config and push
  go to that project. To use your own, create a Firebase project and run
  `flutterfire configure` in `sft-mobile`, which rewrites both files.
- **VATSIM sign-in** needs the sandbox client from step 2: put its ID in `VATSIM_CLIENT_ID`.
- **ATC alerts** need the messaging service below.

iOS works too (`flutter run` on a simulator, from a Mac), but iOS blocks plain HTTP: use
`http://localhost:8080` in `.env.production` and add an App Transport Security exception for
local networking to `ios/Runner/Info.plist` for your own builds.

The app's own docs: [sft-mobile/README.md](../sft-mobile/README.md).

## 4. ATC alerts (optional)

The messaging service stores alert subscriptions and sends push notifications through Firebase
Cloud Messaging when a subscribed controller comes online. It can't run without a Firebase
project, because it signs in to Firebase with a service account.

1. In your Firebase project: Project settings → Service accounts → Generate new private key.
   Save it as `sft-messaging/data/fba.json`. It's a real credential: `data/` is gitignored, so
   keep it there.
2. Configure and start it:

   ```sh
   cd sft-messaging
   cp .env.example .env
   npm ci
   npm start
   ```

   `.env.example` points it at the local MongoDB and API and turns App Check off. Leave
   `FIREBASE_APP_ID` empty while the API's App Check is off.

3. The service listens on port 3000; the app reaches it on `http://10.0.2.2:3000`. Every minute
   it checks the API for online controllers and notifies subscribers.

Push notifications only arrive in an app built with your own Firebase project (see step 3),
since the messages are sent from your project.

## 5. The landing site (optional)

```sh
docker build -f sft-web/Dockerfile -t sft-web .
docker run --rm -p 8081:8080 sft-web
```

Then open http://localhost:8081/. Its "pilots online" counts come from `/api/v2/stats` on the
same host, so they stay empty here.

## Checks

`make check-all` in the repository root runs what CI runs: the app's analyze and tests, the API
build and unit tests, the messaging typecheck and the sft-web image. The app's checks need a
`sft-mobile/.env.production`; a copy of `.env.example` will do.
