# Sim Flights Tracker

Live **VATSIM** and **IVAO** flights, controllers, events and airports, on Android.

This is the 6.x rewrite of the original Sim Flights Tracker app. It talks to the same Java backend,
uses the same Firebase project and ships under the same Android package
(`za.co.simflightstracker.www`), so it updates the existing Play Store app in place.

<p align="center">
  <img src="docs/screenshots/01_home.png" width="19%" alt="Home">
  <img src="docs/screenshots/02_map.png" width="19%" alt="Live map">
  <img src="docs/screenshots/03_flight.png" width="19%" alt="Flight details">
  <img src="docs/screenshots/04_control.png" width="19%" alt="Online ATC">
  <img src="docs/screenshots/05_airport.png" width="19%" alt="Airport">
</p>

---

## Contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [Getting started](#getting-started)
- [Project structure](#project-structure)
- [Architecture](#architecture)
  - [Layers](#layers)
  - [Start-up](#start-up)
  - [Live data](#live-data)
  - [Talking to the backend (App Check)](#talking-to-the-backend-app-check)
  - [Navigation](#navigation)
  - [The map](#the-map)
  - [ATC alerts (push)](#atc-alerts-push)
  - [Event reminders](#event-reminders)
  - [VATSIM sign-in and profile](#vatsim-sign-in-and-profile)
  - [Remote Config notice](#remote-config-notice)
  - [Errors, offline and loading](#errors-offline-and-loading)
- [Design system](#design-system)
- [Localisation](#localisation)
- [Analytics](#analytics)
- [Backend API](#backend-api)
- [Testing](#testing)
- [Releasing](#releasing)

---

## Features

| Area | What it does |
| --- | --- |
| **Home** | Live pilot, controller and observer counts for the selected network, upcoming events, and a few live flights. |
| **Control** | Every online controller, grouped by facility (Center, Approach, Tower, Ground, Delivery…), with a radio-style frequency readout. Tap one for its controller sheet (name, rating, online since, controller info). |
| **Flights** | Searchable list of every airborne flight as a boarding-pass card. |
| **Flight details** | Flown track and remaining route, progress, time to destination and ETA, altitude, speed, heading, squawk, pilot, airline, aircraft and the filed flight plan. The callsign and both airports are tappable (with a first-visit spotlight tip). |
| **Map** | OpenStreetMap vector map with every aircraft (type-specific silhouettes), staffed FIR sectors labelled "*Name* Control", approach circles, and Delivery/Ground/Tower station markers lined up per airport. |
| **Airports** | Search, plus an airport page with METAR, a runway diagram, online ATC and navaids. |
| **Events** | Network events by day, with exact reminders at a chosen lead time. |
| **ATC alerts** | Push notifications when a chosen airport position or FIR comes online. |
| **VATSIM profile** | Sign in with VATSIM: ratings, hours, flight history (with each flight's filed plan) and ATC session history (with session stats). |
| **Stats** | Network statistics computed from the live feed. |
| **Settings** | Network (VATSIM/IVAO), Zulu or local time, language, show tips. |
| **Support** | Tip jar through Google Play in-app purchases, with a boarding-pass thank-you. |
| **Notices** | An app-wide notice from Firebase Remote Config, as an info card or an outage strip. |

---

## Tech stack

| Concern | Choice |
| --- | --- |
| UI | Flutter 3.47 (Impeller), Material 3, custom design system |
| State | [Riverpod 3](https://riverpod.dev) (`flutter_riverpod`), automatic retry disabled |
| Navigation | [go_router](https://pub.dev/packages/go_router), `StatefulShellRoute` for the five tabs |
| HTTP | [dio](https://pub.dev/packages/dio) with an App Check bearer-token interceptor |
| Map | [flutter_map](https://pub.dev/packages/flutter_map) + [vector_map_tiles](https://pub.dev/packages/vector_map_tiles), OpenMapTiles vector tiles from OpenFreeMap with automatic MapTiler fallback, style defined in Dart |
| Firebase | Core, App Check (Play Integrity / debug), Messaging (FCM), Analytics, Remote Config |
| Notifications | `flutter_local_notifications` (exact alarms) + `timezone` |
| Payments | `in_app_purchase` (consumable tips) |
| Config | `flutter_dotenv` (`.env.production`) and `--dart-define`s |
| Fonts | Barlow Semi Condensed, Inter, JetBrains Mono (`google_fonts`) |
| Animation | Lottie (loader), custom painters |
| i18n | `gen-l10n`, 5 languages |

---

## Getting started

### Prerequisites

- Flutter 3.47+ (Dart 3.13+), Android SDK, Java 17.
- These **secret files are not in git**. Get them from the owner or the previous project:

| File | What it is |
| --- | --- |
| `.env.production` | Server URLs and keys (see below) |
| `android/key.properties` | Release signing config |
| `android/app/simflightstracker.keystore` | Upload keystore |
| `.app_check_debug_token` | The App Check debug token registered in Firebase (for test builds and the release check) |

`.env.production` keys:

```
SFT_SERVER_URL                  main API
SFT_NOTIFICATIONS_SERVER_URL    ATC alerts API
VATSIM_AUTH_SERVER_URL          VATSIM Connect
VATSIM_CLIENT_ID
SFT_AUTH_RECIRECT_URL
MAP_TILES_URL                   main vector tiles, {z}/{x}/{y} template
                                (OpenFreeMap, or our own server: infra/map-tiles)
MAPTILER_KEY                    fallback vector tiles (MapTiler)
GOOGLE_MAPS_CLOUD_KEY           (legacy Google map screen)
BANNER_/INTERSTITIAL_AD_UNIT_ID_*   (ads: not used in 6.x yet)
```

### Run

```sh
flutter pub get
flutter run --dart-define=APP_CHECK_DEBUG_TOKEN=$(cat .app_check_debug_token)
```

Debug and profile builds use the App Check **debug provider** with that token. Without it, the
provider prints a new token to logcat that must be added in Firebase → App Check → Manage debug
tokens. For release speed on a device, use `flutter run --profile` with the same define.

### Useful defines (debug and profile only)

| Define | Effect |
| --- | --- |
| `APP_CHECK_DEBUG_TOKEN=<uuid>` | Registered App Check debug token |
| `APP_CHECK_DEBUG=true` | Release builds only: use the debug provider instead of Play Integrity (sideload testing; **never** for the Play bundle) |
| `ANALYTICS=on` | Collect analytics outside release builds (to check events in DebugView) |
| `NOTICE_MESSAGE="…"` / `NOTICE_LEVEL=outage` | Force the Remote Config notice for testing |
| `MY_FLIGHT_CID=<cid>` | Test as a signed-in pilot: treats that VATSIM member as you, so My flight shows while they're flying (any build; never for the Play bundle) |

---

## Project structure

```
lib/
├── main.dart                 start-up: dotenv, Firebase, App Check, reminders, ProviderScope
├── app/
│   ├── router.dart           go_router: 5-tab shell + pushed pages (MaterialPage)
│   └── transitions.dart      slide-in page transition, fade-through tabs
├── core/                     app-wide plumbing
│   ├── env.dart              .env + dart-define access
│   ├── settings.dart         network, clock, language (SharedPreferences) + TimeFormatter
│   ├── l10n.dart             error/facility/phase wording, AppLanguage
│   ├── analytics.dart        screen_view observer, donate event
│   ├── connectivity.dart     online/offline stream
│   ├── notice.dart           Remote Config notice (info / outage)
│   ├── tips.dart             first-visit tips + "Show tips" setting
│   ├── format.dart, geo.dart formatting, distances, Web Mercator
│   └── theme/                colours, type, ThemeData
├── data/
│   ├── sft_api.dart          every backend call (dio), ApiException kinds
│   ├── live_data_provider.dart  20 s polling of the live feed
│   ├── reference_data.dart   bundled airports + FIR boundaries (parsed in isolates)
│   └── models/               JSON models (live, flight, airport, event, VATSIM user…)
├── features/                 one folder per area (screens, widgets, providers)
│   ├── home/ control/ flights/ map/ airport/ events/
│   ├── notifications/ profile/ settings/ stats/ menu/
│   └── support/ feedback/ about/
├── widgets/                  shared UI: shell, error views, notice banner, offline gate,
│                             spotlight, backdrops, readouts…
└── l10n/                     ARB files (en, af, tn, ru, id) + generated code

assets/        data/ (airports, FIR boundaries), images/, lottie/
android/       Android project; res/raw/keep.xml keeps name-referenced resources
docs/          screenshots for this README
tool/          release_check.sh
test/          unit tests
```

---

## Architecture

### Layers

```mermaid
flowchart TB
  subgraph UI["UI (features/ + widgets/)"]
    screens["Screens & sheets<br/>Home · Control · Flights · Map · Menu …"]
    shared["Shared widgets<br/>AppShell · ErrorView · NoticeBanner · OfflineGate · Spotlight"]
  end
  subgraph State["State (Riverpod providers)"]
    live["liveDataProvider<br/>(polls every 20 s)"]
    feature["Feature providers<br/>flightProvider · airportProvider · eventsProvider …"]
    app["App providers<br/>settings · notice · tips · alertsDevice · purchases · online"]
  end
  subgraph Data["Data (data/)"]
    api["SftApi (dio)<br/>+ AppCheckInterceptor"]
    ref["Bundled reference data<br/>airports · FIR boundaries"]
    prefs[("SharedPreferences")]
  end
  subgraph External["Outside the app"]
    backend["SFT API (Java / Spring)"]
    notif["Notifications server"]
    firebase["Firebase<br/>App Check · FCM · Analytics · Remote Config"]
    tiles["MapTiler vector tiles"]
    play["Google Play<br/>Integrity · Billing"]
  end

  screens --> live & feature & app
  shared --> app
  live & feature --> api
  feature --> ref
  app --> prefs
  api --> backend & notif
  api -. bearer token .-> firebase
  app --> firebase
  screens -- map --> tiles
  firebase -. attestation .-> play
  app -- tips --> play
```

- **Screens never call dio directly.** They watch providers; providers call `SftApi`.
- **Riverpod's automatic retry is off** (`ProviderScope(retry: (_, _) => null)`). A failed load shows an
  error with *Try again*, and the live feed already polls by itself.
- **Reference data** (about 58,000 airports and 776 FIR sectors) is bundled as JSON and parsed in a
  background isolate.

### Start-up

`main()` must reach `runApp` no matter what. Every optional step runs through a guard that logs and
skips a failure. (6.0.0 hung on the splash screen when one step threw.)

```mermaid
sequenceDiagram
  autonumber
  participant OS as Android
  participant M as main()
  participant FB as Firebase
  participant AC as App Check
  participant R as Reminders
  participant UI as App

  OS->>M: launch (native splash: navy + SFT logo)
  M->>M: dotenv.load(.env.production)
  M->>FB: Firebase.initializeApp()
  M->>AC: activate (release: Play Integrity / debug: token) [guarded]
  M->>FB: Analytics collection on/off [guarded]
  M->>M: SharedPreferences
  M->>R: init local notifications + timezones [guarded]
  M->>UI: runApp(ProviderScope)
  UI->>UI: first frame (Home)
  UI-->>FB: push token: permission → register/update (background)
  UI-->>FB: Remote Config fetch + realtime listener (background)
```

### Live data

```mermaid
sequenceDiagram
  participant S as Screens
  participant P as liveDataProvider
  participant A as SftApi
  participant B as SFT API

  S->>P: watch
  P->>A: liveData(network)
  A->>B: POST /api/v2/{network}/live-data
  B-->>A: flights, controllers, ATIS, counts
  A-->>P: LiveData
  P-->>S: AsyncData(LiveData)
  loop every 20 s
    P->>A: refresh
    alt success
      A-->>P: new LiveData
    else failure
      P-->>S: keep last good data + refreshError ("last update 2 min ago")
    end
  end
```

Switching the network in Settings (VATSIM ↔ IVAO) changes `networkProvider`, which rebuilds the feed
for the other network. VATSIM-only items (sign-in, profile, transceivers) hide on IVAO.

### Talking to the backend (App Check)

Every request carries a Firebase App Check token. The backend rejects calls without a valid one.

```mermaid
sequenceDiagram
  participant App
  participant AC as Firebase App Check
  participant PI as Play Integrity
  participant API as SFT API

  App->>AC: getToken()
  alt Play-installed release
    AC->>PI: attest the app + device
    PI-->>AC: verdict
  else debug / profile / APP_CHECK_DEBUG
    Note over App,AC: registered debug token
  end
  AC-->>App: App Check token (cached, auto-refreshed)
  App->>API: request + Authorization: Bearer (token)
  API->>AC: verify token
  API-->>App: 200 data / 401–403 → "server refused"
```

> A release APK **sideloaded** onto a phone fails Play Integrity, so it gets no data. Test those
> with `APP_CHECK_DEBUG=true` (as `tool/release_check.sh` does), or install through a Play testing
> track.

### Navigation

```mermaid
flowchart LR
  subgraph Shell["AppShell (bottom bar, fade-through between tabs)"]
    home["/home"]
    control["/control"]
    flights["/flights"]
    map["/map"]
    menu["/menu"]
  end

  flights --> flight["/flight/:callsign"]
  home --> flight
  map --> flight
  flight --> airport["/airport/:icao"]
  menu --> airports["/airports"] --> airport
  menu --> events["/events"]
  home --> events
  menu --> stats["/stats"]
  menu --> notifications["/notifications"]
  menu --> settings["/settings"]
  menu --> profile["/profile"] --> signin["/profile/sign-in"]
  menu --> support["/support"]
  menu --> feature["/feature-request"]
  menu --> about["/about"]

  control -. sheet .-> ctl(["Controller sheet"])
  flight -. sheet .-> airline(["Airline sheet"])
  events -. sheet .-> event(["Event sheet + reminder"])
  profile -. sheet .-> hist(["Flight plan / ATC session sheets"])
```

- Tabs keep their state (scroll, map position) in a `StatefulShellRoute`. Switching tabs fades
  through.
- Pushed pages are `MaterialPage`s with a custom slide-in transition (`app/transitions.dart`).
- Detail views that don't need a URL are bottom sheets.

### The map

```mermaid
flowchart TB
  tiles["VectorTileLayer<br/>OpenMapTiles: OpenFreeMap → MapTiler fallback, dark and light aviation styles (Dart)"]
  sectors["PolygonLayer: staffed FIR sectors (zoom ≤ 9)"]
  circles["CircleLayer: approach / departure (zoom ≤ 11)"]
  route["PolylineLayer: selected flight's track + dashed remainder"]
  stations["MarkerLayer: one D·G·T row per airport"]
  labels["MarkerLayer: sector names + approach callsigns"]
  aircraft["AircraftLayer (one CustomPainter)<br/>all aircraft, culled to the viewport,<br/>per-type silhouettes"]
  ui["Overlay UI: search · legend · notice pill · selected-flight card"]
  tiles --> sectors --> circles --> route --> stations --> labels --> aircraft --> ui
```

- **Tiles:** `MAP_TILES_URL` (OpenFreeMap's free public server, or our own, see
  `infra/map-tiles/`) is the main source. If it fails 3 times in a row, the app uses MapTiler
  for 5 minutes, then tries the main source again (`fallback_tile_provider.dart`).
- **Performance:** thousands of aircraft are drawn by a single painter that reads the camera at
  paint time and repaints on a `ValueNotifier` ticked by map movement, not by thousands of marker
  widgets.
- **Aircraft types:** `aircraft_category.dart` maps about 250 ICAO type codes to 9 silhouettes
  (from `flightPlan.aircraftShort`).
- **Style caching:** rendered tiles are cached by the style's `id` and `metadata.version`, so
  **bump the version** in `aviation_style.dart` after any style change.
- **Sector labels** come from the FIR file's names, cleaned of frequencies and parent units, with
  "Control" added unless the name already says ACC, Radar, Oceanic and so on.

### ATC alerts (push)

```mermaid
sequenceDiagram
  participant App
  participant FCM as Firebase Messaging
  participant API as SFT API
  participant N as Notifications server

  Note over App: at every launch
  App->>App: ask notification permission (once)
  App->>FCM: getToken()
  alt no stored token id
    App->>API: POST /api/v2/messaging/token/register
    API-->>App: tokenId (stored)
  else token rotated
    App->>API: POST /api/v2/messaging/token/update
  end
  FCM-->>App: onTokenRefresh → update

  Note over App,N: user adds an alert (airport position or FIR)
  App->>N: POST /api/v1/subscribe {tokenId, callsign, network}
  N-->>FCM: when that position comes online
  FCM-->>App: push notification
```

The token is stored under the same `SharedPreferences` keys as the 5.x app
(`firebaseMessagingToken`, `firebaseMessagingTokenId`), so upgrades keep their alerts.

### Event reminders

Exact local notifications (`USE_EXACT_ALARM`), scheduled with `timezone`, at a lead time chosen per
event. Tapping one opens the events list. The small icon `ic_stat_sft` is looked up **by name**, so
it must be listed in `android/app/src/main/res/raw/keep.xml`. Otherwise release resource shrinking
removes it (see [Testing](#testing)).

### VATSIM sign-in and profile

```mermaid
sequenceDiagram
  participant App
  participant API as SFT API
  participant V as VATSIM Connect

  App->>API: POST /api/v2/vatsim/auth/start
  API-->>App: authId + VATSIM authorize URL
  App->>V: WebView sign-in
  V-->>API: OAuth callback
  App->>API: POST /api/v2/vatsim/user/details/{authId}
  API-->>App: name, CID, ratings, division
  App->>API: history/hours, history/flights, history/plans, history/atc
  Note over App: flights are matched to filed plans by connection id
```

### My flight

While the signed-in VATSIM member is flying, their flight is marked with a coral outline and glow and a YOU tag: a pinned card on Home, pinned at the top of the Flights list, a "Your flight" version of Flight details, and a white plane with a coral halo, label and track on the Map, with a "Go to my flight" button.

`myFlightProvider` asks the backend for the flight the member's CID is connected with (`POST /api/v2/vatsim/members/{cid}/flight`, with every live-data refresh) and looks its callsign up in the live data. Nothing shows on IVAO, when signed out, or when connected as a controller.

### Event mode

"View on map" on a live event's card puts the Map in event mode (`eventModeProvider`): an event bar replaces the legend, the event's airports get coral rings with live flight counts, and other traffic is greyed out or, with the toggle, hidden. An event flight is any online flight departing from or arriving at an event airport; the feed has no way to tell whether it's really taking part. The airports come from `/events/{id}`. It ends with Exit, when the event finishes, or when the network changes.

### Remote Config notice

| Key | Type | Meaning |
| --- | --- | --- |
| `has_notice` | bool | Show a notice |
| `notice_message` | string | The text, shown as typed |
| `notice_level` | string | `info` (default) or `outage` |

```mermaid
flowchart LR
  rc["Remote Config<br/>(fetch at launch + realtime updates)"] --> n{notice_level}
  n -- info --> card["Info card (NOTAM)<br/>Home + list tabs<br/>dismissible, remembered by message hash"]
  n -- outage --> strip["Amber strip above every tab<br/>collapsible, not dismissible"]
  n --> pill["Map: one-line pill under search<br/>(teal info / amber outage)"]
```

### Errors, offline and loading

| Situation | What the user sees |
| --- | --- |
| Loading | Lottie plane-in-clouds loader (`Loading`) |
| A section failed | `ErrorPanel`: full layout (radar badge, title, message, coral *Try again*, mono code like `NET-TIMEOUT`) or a compact card when space is short |
| A page failed / flight gone | `ErrorView`: full page, e.g. "SAA255 has left the network" (`FLT-410`) |
| Search with no results | Inline "No matches" card |
| No network at all | `OfflineGate` covers the whole app and clears itself when the connection returns, then refreshes live data |

Error kinds come from `ApiErrorKind` (offline, timeout, refused, server…) and are worded per
language by `describeError`.

---

## Design system

The "aviation" look: dark navy, a dotted radar backdrop, boarding-pass tickets, radio-style
frequency readouts and coral-rule headings.

| Token | Hex | Use |
| --- | --- | --- |
| `background` | `#151926` | page background |
| `backdrop` | `#0F131D` | dotted headers |
| `surface` | `#1E2436` | cards |
| `teal` / `tealBright` | `#2A9D8F` / `#5FD3C4` | accents, selection, links |
| `coral` | `#E76F51` | **primary actions only**, aircraft |
| `text` / `textMuted` | `#EEF1F7` / `#A3ACC2` | text |

Type: **Barlow Semi Condensed** (display), **Inter** (body), **JetBrains Mono** (callsigns,
frequencies, codes). Shared pieces live in `widgets/` (`DottedBackdrop`, `TicketDivider`,
`Readout`, `RuleHeading`, `ErrorBadge`…).

Full screen designs, including the notice banner variants and tablet layouts, are on the design
canvas: <https://claude.ai/artifact/PFjB7CrVsPW6wXCrfuHAdD>.

---

## Localisation

English, Afrikaans, Setswana, Russian and Indonesian, in `lib/l10n/app_*.arb`, generated with
`flutter gen-l10n`. Setswana has no Flutter Material strings, so `core/tswana_material_localizations.dart`
provides them. The language follows the device unless one is picked in Settings. Callsign words
("Control") stay in English, as on the radio.

> The Setswana, Russian and Indonesian wording should get a native speaker's review.

---

## Analytics

Collected in release builds only (or with `ANALYTICS=on`):

| Event | When |
| --- | --- |
| `screen_view` | Every tab switch (`/home`, `/control`, …) and every pushed page, named by route pattern (`/flight/:callsign`) |
| `donate_button_click` | "Buy me a coffee" tapped (`dateTime` param) |

---

## Backend API

The Java/Spring API (separate repository) and the notifications server. All calls are `POST`, with
the App Check bearer token. `{network}` is `vatsim` or `ivao`.

| Endpoint | Used for |
| --- | --- |
| `/api/v2/{network}/live-data` | Live feed (flights, controllers, ATIS) |
| `/api/v2/{network}/flights/{callsign}` | Flight details |
| `/api/v2/{network}/flights/{callsign}/track` | Flown track |
| `/api/v2/{network}/atc/{callsign}` | Controller details |
| `/api/v2/vatsim/transceivers` | Station positions (map markers) |
| `/api/v2/airport/{icao}` · `/api/v2/airport/{query}` | Airport page · search |
| `/api/v2/vatsim/metar/{icao}` | METAR |
| `/api/v2/airline/{icao}` · `/api/v2/aircraft/{icao}` | Airline · aircraft type |
| `/api/v2/{network}/events` · `/events/{id}` | Events |
| `/api/v2/vatsim/auth/start` · `/user/details/{authId}` · `/user/logout/{authId}` | VATSIM sign-in |
| `/api/v2/vatsim/history/{hours,flights/{cid}/{offset},plans,atc}/{cid}` | Profile and history |
| `/api/v2/messaging/token/{register,update}` | FCM token |
| `/api/v2/suggestions` | Feature requests |
| `{notifications}/api/v1/subscriptions/{all,mute,remove}` · `/api/v1/subscribe` | ATC alerts |

---

## Testing

```sh
flutter analyze
flutter test
```

| Test | Guards |
| --- | --- |
| `aircraft_category_test.dart` | Aircraft type → silhouette mapping |
| `sector_label_test.dart` | FIR name clean-up for map labels |
| `android_resources_test.dart` | Every Android resource referenced **by name** from Dart exists and is in `res/raw/keep.xml` (the 6.0.0 splash-hang bug) |

Changes are checked on real phones over wireless adb (`flutter run --profile` for release speed).

---

## Releasing

Full steps are in [`RELEASING.md`](RELEASING.md).

```mermaid
flowchart LR
  bump["Bump version<br/>pubspec.yaml"] --> gate["tool/release_check.sh<br/>(phone connected)"]
  gate --> pass{PASS?}
  pass -- no --> fix["Fix"] --> gate
  pass -- yes --> aab["app-release.aab<br/>(upload-key signed)"]
  aab --> internal["Play internal testing<br/>(proves Play Integrity)"] --> prod["Production"]
```

`tool/release_check.sh` runs analyze and tests, then installs and cold-starts a **real release
build** (same shrinking and signature as Play) on the connected phone. It fails on start-up
errors, a crash, a hang on the splash screen, or Home not going live. Finally it builds the Play
bundle and checks it doesn't contain the App Check debug token.

Signing comes from `android/key.properties` + the keystore (both gitignored). Without them,
release builds fall back to debug keys.

Since 6.0.0 the minimum Android version is **7.0 (API 24)**, which comes from Flutter and current
Firebase.
