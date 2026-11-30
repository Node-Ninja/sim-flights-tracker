# Known issues

These came from a code review on 2026-11-01. None of them need an app change, unless noted.

## Limits of the current design

- **One replica only.** Tracks are in memory, so each extra pod would hold its own copy.
- **Each deploy causes a short outage.** There's one replica and no health probes.
- **Track points are still all saved.** About 110 inserts a second go over the SSH tunnel, including repeated positions for parked aircraft. On the one flight measured, about 7% of its points were repeats.
- **The app downloads a whole track every 20 seconds while a flight is open.** Fixing this would need an app change.
- **Sign-in IDs are in URLs.** Moving them to a header needs an app change. The access log masks them for now.

## Bugs

| Issue | Effect | Where |
|---|---|---|
| Stats fail if a network never loaded | `/api/v2/stats` answers 400, and the landing page shows no numbers | `GeneralController` |
| Old positions saved during an outage | If a refresh keeps failing, tracks keep getting the last known position with new timestamps | `SftSchedules` |
| Tracks merge or vanish | A short disconnect loses a track, and a new leg without disconnecting joins the old one | `TrackUpdaterService` |
| Token `switch` has no `break`s | Setting the IVAO token overwrites all three. Harmless today, since only IVAO uses it | `AuthenticatedRestClient` |
| Retry settings don't work | `@Retryable` on a private method has no effect, the named recovery method doesn't exist, and a 401 doesn't get a new token | `AuthenticatedRestClient` |
| Every failure answers 400 | Outages, bugs and unknown pages look the same in logs | `AppExceptionHandler` |

## Maintenance

| Issue | Suggested fix |
|---|---|
| Spring Boot 3.2.5 is old | Upgrade |
| Container runs as root | Add a non-root user to the `Dockerfile` |
| Swagger is on in production, behind App Check | Turn it off in production |
| No Mongo socket timeout configured | Add timeouts to the connection |
| Sidecar installs autossh with `apk add` on every start | Use an image with it built in, so a restart doesn't depend on that download |
| Dead code: `FluentBitHttpAppender`, `FlightTracksRepository.findByCallsign`, Navigraph, `V1__Init.sql` | Remove |
| OTEL settings are left in the k8s manifest, though OTEL was removed from the API | Remove |
| Test coverage is thin, and builds skip tests | Add tests and run them before building images |
