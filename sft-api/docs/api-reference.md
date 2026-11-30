# API reference

The base URL is `https://www.simflightstracker.com`. All endpoints need a Firebase App Check token (`Authorization: Bearer <token>`) unless marked **Public**. Interactive docs from springdoc are behind App Check too.

Many read endpoints use POST, for historical reasons. The app depends on the methods shown, so they can't change without an app update.

## VATSIM: `/api/v2/vatsim`

| Method | Path | Returns | Data comes from |
|---|---|---|---|
| POST | `/live-data` | Flights, controllers and ATIS summaries | Memory, built once per refresh |
| POST | `/flights/{callSign}` | One flight | Memory |
| POST | `/members/{vatsimId}/flight` | The flight a member is connected with, or an empty response when they aren't flying | Memory |
| POST | `/flights/{callSign}/track` | Flight track | Memory, see [Reading a track](data-flows.md#reading-a-track) |
| POST | `/atc/{callSign}` | One controller | Memory |
| POST | `/transceivers` | Transceivers for DEL, GND, TWR, APP, DEP and CTR stations | Memory, built once per refresh |
| POST | `/metar/{icaoId}` | METAR text | VATSIM, cached 2 minutes |
| POST | `/events` | Latest events | VATSIM, cached 5 minutes |
| POST | `/events/{eventId}` | One event | VATSIM, cached 5 minutes |
| POST | `/bookings` | ATC bookings that haven't ended and start within 7 days, by start time; `start` and `end` in ISO-8601 UTC, `type` one of `booking`, `event`, `training`, `exam` | VATSIM ATC Bookings, cached 5 minutes |
| POST | `/history/flights/{vatsimId}/{offset}` | A member's flights | VATSIM |
| POST | `/history/plans/{vatsimId}` | A member's flight plans | VATSIM |
| POST | `/history/atc/{vatsimId}` | A member's ATC sessions | VATSIM |
| POST | `/history/hours/{vatsimId}` | A member's hours | VATSIM |
| POST | `/auth/start` | A new `authId` | MongoDB |
| POST | `/user/details/{authId}` | The signed-in user's profile | VATSIM, using tokens from MongoDB |
| POST | `/user/logout/{authId}` | `OK`, and deletes the sign-in | MongoDB |

## IVAO: `/api/v2/ivao`

| Method | Path | Returns | Data comes from |
|---|---|---|---|
| POST | `/live-data` | Flights and controllers summaries | Memory, built once per refresh |
| POST | `/flights` | All flight summaries | Memory |
| POST | `/flights/{callsign}` | One flight | Memory |
| POST | `/flights/{callSign}/track` | Flight track | Memory |
| POST | `/atc/{callsign}` | One controller | Memory |
| POST | `/events` | Events | IVAO, cached 5 minutes |
| POST | `/events/{eventId}` | One event | IVAO, cached 5 minutes |

## Reference data

| Method | Path | Returns | Data comes from |
|---|---|---|---|
| GET | `/api/v2/airport/{icaoId}` | One airport | MongoDB, cached 24 hours |
| POST | `/api/v2/airport/{query}` | Up to 10 matching airports | MongoDB, cached 1 hour |
| GET | `/api/v2/airline/{icaoId}` | One airline | MongoDB, cached 24 hours |
| GET | `/api/v2/aircraft/{aircraftId}` | One aircraft type | IVAO, cached 24 hours |

## Other

| Method | Path | Returns | Notes |
|---|---|---|---|
| GET | `/api/v2/stats` | Pilot and controller totals per network | **Public**, memory |
| POST | `/api/v2/messaging/token/register` | A new `tokenId` | Saves a push token |
| POST | `/api/v2/messaging/token/update` | The `tokenId` | Replaces a rotated push token |
| POST | `/api/v2/suggestions` | `true` or `false` | Saves a feature request |
| GET | `/oauth/callback` | Redirect to `/oauth/complete` | **Public**, VATSIM sends users here |

## Public files

These don't need App Check: `/`, `/index.html`, `/privacy.html`, `/terms.html`, `/assets/**`, `/airlines/**`, `/app-ads.txt`, `/robots.txt`, `/favicon.ico`, `/sft_transparent.png`, and the older `/_1.jpg` to `/_5.png` images. `/oauth/complete` is public too. The full list is in `WebMvcConfig`.

## Examples

Live data:

```json
{ "flights": [ ], "controllers": [ ], "atis": [ ] }
```

A track. Points may not be in time order when read from MongoDB before the first update, so the app sorts them:

```json
{
  "callsign": "BAW7L",
  "points": [
    { "latitude": 51.47, "longitude": -0.45, "altitude": 83, "timestamp": 1793560000000, "speed": 0 }
  ]
}
```

Stats:

```json
{ "totalVatsimFlights": 2425, "totalVatsimControllers": 283, "totalIvaoFlights": 840, "totalIvaoControllers": 79 }
```

An error:

```json
{ "message": "Something went wrong. Please try again later", "statusCode": "BAD_REQUEST", "errorCode": "FAIL_BAD_REQUEST", "timestamp": "2026-11-01T17:43:56.416" }
```

## Status codes

| Status | Meaning |
|---|---|
| 200 | Success. An unknown flight, controller or airline answers 200 with an empty result, and the app relies on that for flights that have gone offline |
| 302 | Sign-in redirect |
| 400 | Any failure, including network outages and unknown pages. See [Known issues](known-issues.md) |
| 401 | App Check token missing, expired, for the wrong project, or its signing key couldn't be fetched |
| 403 | App Check token has a bad signature |

## Response headers

- `Vary: Accept-Encoding` on live data and transceivers
- `Content-Encoding: gzip` when the client asks for it
- `Access-Control-Allow-Origin: *` and `Cache-Control: no-store, no-cache, must-revalidate` on live endpoints (`ResponseHeaderFilter`)
