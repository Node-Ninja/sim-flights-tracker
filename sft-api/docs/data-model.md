# Data model

## In memory

Everything here is lost on restart and rebuilt afterwards.

| Data | Where | Refreshed | Rebuilt from |
|---|---|---|---|
| VATSIM pilots, controllers, ATIS, transceivers | `VatsimLiveDataCache` | Every 20 s | VATSIM |
| IVAO flights and controllers | `IvaoLiveDataCache` | Every 20 s | IVAO |
| Finished live data responses | `LiveDataResponseCache` | On the first request after a refresh | The caches above |
| Flight tracks | `TrackUpdaterService` | One point per flight every 22 s | New points, plus MongoDB when requested |
| Reference data, events, METAR | Caffeine caches | 2 minutes to 24 hours | MongoDB, VATSIM or IVAO |

Tracks are the largest part. They're estimated at about 50–60 MB for 860,000 points, and could double during big events.

## MongoDB

Database: `simflightstracker`.

```mermaid
erDiagram
    flight_tracks_vatsim {
        ObjectId _id
        string callsign "indexed"
        double latitude
        double longitude
        int altitude
        long timestamp "milliseconds"
        int speed
    }
    flight_tracks_ivao {
        ObjectId _id
        string callsign "indexed"
        double latitude
        double longitude
        int altitude
        long timestamp "milliseconds"
        int speed
    }
    auth {
        string authId
        string simNetwork
        string type
        string token "access token"
        string refresh "refresh token"
        int expiresIn
        date expiryDate
        date refreshExpiryDate
    }
    firebase_device_tokens {
        ObjectId _id
        string tokenId
        string token
        string platform
        string device
        date createdAt
        date updatedAt
    }
    firebase_device_tokens_stale {
        string _id
        string token
        date createdAt
        date updatedAt
    }
    suggestions {
        string suggestionId
        string simNetwork
        string title
        string description
        string submitter "optional email"
        string os
        string deviceName
        string status
        date createdAt
        date updatedAt
    }
    airports {
        ObjectId _id
        string ident "ICAO"
        string iata_code
        string name
        string iso_country
        array freqs
        array runways
        array navaids
    }
    airlines {
        ObjectId _id
        string icao
        string iata
        string name
        string callsign
        string country
        bool hasCustomLogo
    }
```

These collections don't reference each other.

| Collection | Written by | Removed when | Personal data |
|---|---|---|---|
| `flight_tracks_*` | `generatePaths` | The flight goes offline | Callsign and position, from public feeds |
| `auth` | Sign-in | Sign-out, or when an expired sign-in is next used | VATSIM tokens |
| `firebase_device_tokens` | App | Never | Push token, platform, OS version |
| `firebase_device_tokens_stale` | Token updates | Never, and nothing reads it | Old push token |
| `suggestions` | App | Never | Optional email address |
| `airports`, `airlines` | Imported | Not applicable | None |

The notifications service uses the same database for alert subscriptions. Those collections aren't described here.

`auth` stores tokens only, not a copy of the user's profile, even though `AuthRecord` has a field for one.

If this table changes, check `privacy.html`, which describes what's kept and for how long.

`src/main/resources/db/migration/V1__Init.sql` is left over from an older SQL design and isn't used.
