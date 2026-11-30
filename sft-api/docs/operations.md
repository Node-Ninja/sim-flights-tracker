# Operations

## Deploying

```mermaid
flowchart LR
    Code["Commit on develop"] --> Build["./mvnw clean package -DskipTests"]
    Build --> Image["docker build"]
    Image --> Push["docker push"]
    Push --> K8s["Set the tag in the k8s repo"]
    K8s --> Git["git push"]
    Git --> Argo["Argo CD rolls it out"]
```

```sh
# In this repo
./mvnw clean package -DskipTests
docker build --build-arg APP_VERSION=<pom version> -t $IMAGE_NAME/sim-flights-tracker:vYY.MM.N .
docker push $IMAGE_NAME/sim-flights-tracker:vYY.MM.N

# In the k8s repo: set the tag in sim-flights-tracker/sim-flights-tracker.yaml, then
git commit -am "sim-flights-tracker: api vYY.MM.N (what changed)"
git push
```

`APP_VERSION` must match the version in `pom.xml`. Image tags are the year, month and a counter, for example `v26.11.5`.

There is one replica and no health probes, so each deploy causes a short outage.

GitHub Actions in the monorepo root (`.github/workflows/images.yml`) can build and push the image instead, run by hand with the tag.

### After deploying

- `https://www.simflightstracker.com/`, `/privacy.html` and `/terms.html` load, with their images
- `/api/v2/stats` returns numbers
- The app shows flights, and opening one shows its track
- The logs show 200s, not 401s

### Rolling back

Set the previous tag in the k8s repo and push. Tracks survive, because they're restored from MongoDB.

## Logs

Each request is one line on stdout:

```
<client> - - [<time>] "<request>" <status> <bytes> "<referer>" "<user agent>" "<x-forwarded-for>" <duration>
```

```sh
# Follow the API, without the notifications service
kubectl logs -n services deploy/sim-flights-tracker -c sim-flights-tracker -f | grep -v '"node"'

# Time, path, status, bytes and duration for app traffic
kubectl logs -n services deploy/sim-flights-tracker -c sim-flights-tracker --since=30m \
  | grep Dart | awk '{print $4, $7, $9, $10, $NF}'

# Bytes sent per endpoint type, largest first
kubectl logs -n services deploy/sim-flights-tracker -c sim-flights-tracker --since=1h \
  | grep '\] "' | awk '{n=$7; gsub(/\/[A-Z0-9_-]+(\/track)?$/,"",n); b[n]+=$10} END {for (k in b) print b[k], k}' | sort -rn | head

# Errors and application messages
kubectl logs -n services deploy/sim-flights-tracker -c sim-flights-tracker --since=1h | grep -v '\] "' | tail -40

# The Mongo tunnel
kubectl logs -n services deploy/sim-flights-tracker -c mongo-ssh-tunnel --since=1h | tail -20
```

Log lines with a `10.244.x.x` client and user agent `node` are the notifications service.

Logs are rotated by Kubernetes and lost when the pod is replaced. They contain IP addresses, and the privacy policy says server logs are kept for a short time, so check it before adding long-term log storage.

## Metrics

metrics-server provides current values, with no history:

```sh
kubectl top nodes
kubectl top pods -n services --containers | grep sim-flights
```

What's normal is still being established. On 2026-11-01, soon after a restart, the pod used 6m CPU and 474 MiB.

Java can use up to a quarter of a node's RAM by default, about 4 GB, and it uses more before cleaning up. Growth alone isn't a problem. Memory that keeps climbing for days without levelling off would be.

## Troubleshooting

| Symptom | Likely cause | What to do |
|---|---|---|
| App shows errors, logs show 401 | App Check failing, or Firebase keys can't be downloaded | Check `FIREBASE_PROJECT_NAME` and that the pod can reach `firebaseappcheck.googleapis.com` |
| A public file answers 401 | Not in the `WebMvcConfig` exclusions | Move it under `/assets/` or add it, then rebuild |
| A page redirects or gets a Cloudflare block page | A Cloudflare rule, since it never reaches the API | Check Redirect Rules and WAF rules in the Cloudflare dashboard |
| An unknown page answers 400 | Normal for now | See [Known issues](known-issues.md) |
| `/api/v2/stats` answers 400 | A network's data hasn't loaded | Check the logs for failed refreshes, usually IVAO credentials |
| Live data is stale | Refreshes are failing | Look for `Could not refresh` in the logs |
| First view of a track is slow | Normal for flights already online at startup | Repeat views should take milliseconds |
| Every track view is slow | Tracks aren't being served from memory | Check for `Could not restore track` in the logs, and the tunnel |
| Airline or airport edits don't show | They're cached for 24 hours | Wait, or restart the pod |
| `Could not save tracks` in the logs | MongoDB or the tunnel is down | Check the sidecar's logs. Tracks keep working from memory, but a restart would lose points from this period |
| High upload | Compression, or heavy traffic | Check the bytes column in the logs. `/live-data` should be about 100 KB |
