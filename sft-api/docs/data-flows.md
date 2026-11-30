# Data flows

## Live data refresh

A background job replaces the cached data every 20 seconds. IVAO works the same way, with `pilots` and `atc` fetched using an OAuth token. If a fetch fails, the previous data stays.

```mermaid
sequenceDiagram
    participant Job as SftSchedules
    participant V as VATSIM
    participant Cache as VatsimLiveDataCache

    loop Every 20 seconds
        Job->>V: GET vatsim-data.json
        V-->>Job: Pilots, controllers, ATIS
        Job->>V: GET transceivers-data.json
        V-->>Job: Transceivers
        Job->>Cache: Replace cached data
    end
```

## Live data request

The first request after a refresh builds the response, and every other request gets the same bytes.

```mermaid
sequenceDiagram
    participant App
    participant Check as AppCheckInterceptor
    participant C as VatsimController
    participant R as LiveDataResponseCache
    participant Cache as VatsimLiveDataCache

    App->>Check: POST /api/v2/vatsim/live-data
    Check->>C: Token is valid
    C->>Cache: Get current data
    Cache-->>C: Data object
    C->>R: Respond for this data object
    alt Data was refreshed since the last build
        R->>R: Map to summaries, write JSON, gzip
    end
    R-->>App: JSON or gzip, depending on Accept-Encoding
```

## App Check

```mermaid
sequenceDiagram
    participant App
    participant F as Firebase
    participant I as AppCheckInterceptor

    App->>F: Get App Check token
    F-->>App: Signed token
    App->>I: Request with Authorization: Bearer token
    I->>I: Check audience and expiry
    alt Key is not in the 12-hour cache
        I->>F: Download public keys
        F-->>I: Keys
    end
    I->>I: Verify the signature
    alt Token is valid
        I-->>App: Request continues to the controller
    else Signature doesn't match
        I-->>App: 403
    else Missing, expired or wrong audience
        I-->>App: 401
    end
```

Paths excluded in `WebMvcConfig` skip this check, for example the website and `/api/v2/stats`.

## Saving track points

```mermaid
sequenceDiagram
    participant Job as generatePaths
    participant Cache as Live data caches
    participant T as TrackUpdaterService
    participant M as MongoDB

    loop Every 22 seconds, for each network
        Job->>Cache: Get online flights
        Job->>T: updateTracks
        T->>T: Add one point to each track in memory
        T->>M: Insert the same points
        Job->>T: removeStaleTracks
        T->>T: Drop tracks of flights no longer online
        alt First run since startup
            T->>M: Delete every callsign not online ($nin)
        else Later runs
            T->>M: Delete only callsigns that just left ($in)
        end
    end
```

Memory is updated first. If MongoDB can't be reached, the app still gets current tracks, the error is logged, and failed removals are tried again on the next run.

## Reading a track

```mermaid
flowchart TD
    Start["POST /flights/{callsign}/track"] --> InMem{"Track in memory?"}
    InMem -- "No" --> Started{"Has generatePaths run since startup?"}
    Started -- "Yes" --> Empty["Answer with no points"]
    Started -- "No" --> ReadMongo["Read MongoDB and answer"]
    InMem -- "Yes" --> Earlier{"Could MongoDB hold earlier points?"}
    Earlier -- "No: first seen after startup" --> Answer["Answer from memory"]
    Earlier -- "Yes: online at startup" --> Load["Load from MongoDB once"]
    Load --> Ok{"Did the read work?"}
    Ok -- "Yes" --> Merge["Add earlier points, sorted by time"]
    Merge --> Answer
    Ok -- "No" --> Retry["Log it, try again on the next request"]
    Retry --> Answer
```

Only readers wait for that load, so new points can still be added while it runs. If several people open the same flight at once, only the first one reads MongoDB.

## Restart

```mermaid
sequenceDiagram
    participant Old as Old pod
    participant M as MongoDB
    participant New as New pod
    participant App

    Old->>M: Points saved as they arrive
    Note over Old: Pod stops, memory is lost
    New->>New: First generatePaths run
    New->>New: Flights online now are marked "may have earlier points"
    New->>M: Delete tracks of flights no longer online
    App->>New: Open a flight that was already online
    New->>M: Load its earlier points
    M-->>New: Points
    New-->>App: Full track
    App->>New: Open the same flight again
    New-->>App: Full track from memory
```

## VATSIM sign-in

```mermaid
sequenceDiagram
    participant App
    participant API
    participant M as MongoDB
    participant V as VATSIM

    App->>API: POST /api/v2/vatsim/auth/start
    API->>M: Create an auth record
    API-->>App: authId
    App->>V: Open the sign-in page in a web view, state = authId
    V-->>API: GET /oauth/callback with code and state
    API->>V: Exchange the code for tokens
    V-->>API: Access and refresh tokens
    API->>M: Save tokens on the auth record
    API-->>App: Redirect to /oauth/complete with state and status
    App->>App: Catch that URL, store authId
    App->>API: POST /api/v2/vatsim/user/details/authId
    API->>M: Get the auth record
    opt Access token expired
        API->>V: Refresh it
        API->>M: Save new tokens
    end
    API->>V: Get the user's profile
    V-->>API: Profile
    API-->>App: Profile (not stored)
    App->>API: POST /api/v2/vatsim/user/logout/authId
    API->>M: Delete the auth record
```

The app asks VATSIM for `vatsim_details`, `full_name` and `country`, not the user's email address.

## Push notifications and alerts

```mermaid
sequenceDiagram
    participant App
    participant API
    participant N as Notifications service
    participant F as Firebase Cloud Messaging

    App->>F: Get a device token
    App->>API: POST /api/v2/messaging/token/register
    API-->>App: tokenId
    App->>N: Subscribe to a position, using tokenId
    loop Regularly
        N->>API: POST live-data (VATSIM and IVAO)
        API-->>N: Who is online
        N->>F: Notify subscribers when a position comes online
        F-->>App: Push notification
    end
```

Event reminders are different: they're scheduled on the device and don't involve the API.

## Website

```mermaid
sequenceDiagram
    participant B as Browser
    participant API
    participant Cache as Live data caches

    B->>API: GET /
    API-->>B: index.html, no App Check needed
    B->>API: GET /assets/site/...
    API-->>B: Images, badges, stylesheet
    B->>API: GET /api/v2/stats
    API->>Cache: Count flights and controllers
    API-->>B: Live totals
```
