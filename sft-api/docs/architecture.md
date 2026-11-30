# Architecture

The API sits between the app and two flight simulation networks, VATSIM and IVAO. It fetches their data on a timer, keeps it in memory, and serves it to the app. This means the number of app users barely affects how often the networks are called.

## System context

```mermaid
flowchart LR
    App["Sim Flights Tracker app"]
    Browser["Website visitors"]
    API["Sim Flights Tracker API"]
    Notif["Notifications service (sft-messaging)"]
    Mongo[("MongoDB on a VPS")]
    Vatsim["VATSIM data, events, METAR and sign-in"]
    Ivao["IVAO API"]
    Firebase["Firebase App Check and Cloud Messaging"]

    App -- "live data, tracks, reference data" --> API
    App -- "alert subscriptions" --> Notif
    Browser -- "website, /api/v2/stats" --> API
    API -- "polls every 20 s" --> Vatsim
    API -- "polls every 20 s" --> Ivao
    API -- "reads and writes" --> Mongo
    API -- "downloads public keys" --> Firebase
    Notif -- "polls live data" --> API
    Notif -- "sends push notifications" --> Firebase
    Notif --> Mongo
    App -- "gets App Check token" --> Firebase
```

The notifications service is a separate project. What's shown here comes from its Kubernetes manifest and the API's access logs, not its source code.

## Inside the API

```mermaid
flowchart TB
    Client["Incoming request"] --> Log["Access log (AccessLogConfig)"]
    Log --> Gzip["Tomcat compression"]
    Gzip --> Check["App Check (AppCheckInterceptor)"]
    Check --> Controllers["Controllers"]

    Controllers --> Responses["LiveDataResponseCache"]
    Controllers --> Tracks["TrackUpdaterService"]
    Controllers --> Services["Vatsim, Ivao, Airport, Airline services"]
    Services --> Caches["Caffeine caches (CacheConfig)"]

    Responses --> Live["VatsimLiveDataCache, IvaoLiveDataCache"]
    Services --> Live
    Caches --> Networks["VATSIM and IVAO"]
    Caches --> Mongo[("MongoDB")]

    Jobs["SftSchedules: 3 threads"] --> Live
    Jobs --> Tracks
    Jobs --> Networks
    Tracks --> TrackMem["Tracks in memory"]
    Tracks --> Mongo
```

| Component | Role |
|---|---|
| `SftSchedules` | Background jobs that refresh live data and add track points |
| `VatsimLiveDataCache`, `IvaoLiveDataCache` | The latest network data, replaced on each refresh |
| `LiveDataResponseCache` | Finished live data and transceiver responses, as JSON and gzip |
| `TrackUpdaterService` | Flight tracks in memory, with a copy in MongoDB |
| `CacheConfig` | Short-lived caches for reference data, events and METAR |
| `AppCheckInterceptor` | Rejects requests without a valid Firebase App Check token |
| `AccessLogConfig` | One nginx-style log line per request |
| `WebMvcConfig` | The list of paths that don't need App Check |

### Design choices

- **Live data lives in memory.** App requests never wait for VATSIM or IVAO to answer, and adding users doesn't add calls to them.
- **Tracks are served from memory.** MongoDB is reached through an SSH tunnel, which is slow for large reads. MongoDB is only used to restore tracks after a restart.
- **Responses are built once per refresh.** Serialising and compressing about 2,400 flights for every request would waste CPU.
- **No app changes were needed for any of this.** The response formats stayed the same.

## Deployment

```mermaid
flowchart TB
    Users["App and website users"] --> CF["Cloudflare"]
    CF --> Tunnel["cloudflared: 2 replicas"]

    subgraph Cluster["Kubernetes cluster: 3 nodes"]
        Tunnel --> GW["Cilium Gateway: main"]
        GW -- "www.simflightstracker.com" --> APIsvc["sim-flights-tracker Service"]
        GW -- "notifications.simflightstracker.com" --> Notifsvc["sim-flights-tracker-messaging Service"]

        subgraph APIpod["API pod: 1 replica"]
            API["API container, port 8080"]
            Side1["mongo-ssh-tunnel sidecar"]
            API -- "127.0.0.1:27017" --> Side1
        end

        subgraph Notifpod["Notifications pod: 1 replica"]
            Notif["Node.js container, port 3000"]
            Side2["mongo-ssh-tunnel sidecar"]
            Notif -- "127.0.0.1:27017" --> Side2
        end

        APIsvc --> API
        Notifsvc --> Notif
        Notif -- "live data" --> APIsvc
    end

    Side1 -- "SSH" --> VPS[("VPS: MongoDB")]
    Side2 -- "SSH" --> VPS
    Argo["Argo CD"] -. "applies manifests from the k8s repo" .-> Cluster
```

Manifests are in the k8s repo, under `sim-flights-tracker/` and `config/httproute/simflightstracker.yaml`. See [Operations](operations.md) for how to deploy.
