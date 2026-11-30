# Sim Flights Tracker

Live VATSIM and IVAO traffic on a map: a Flutter app for Android and iOS, a Spring Boot API,
a Node.js push notification service, and the www.simflightstracker.com landing site.

![Sim Flights Tracker architecture](docs/architecture.png)

The diagram's source is `docs/architecture.svg`; edit it and re-export the PNG at 2x.

This is one repository holding every project side by side. The folders were separate repos
until 2026-11-30 and were brought in without their history; the old repos keep it.

| Folder | What it is | Came from |
|------|------------|-----------|
| `sft-mobile` | Flutter app (Android and iOS), version 6.2.0+190 | `sim-flights-tracker-app-v6-plus`, main at f8f1456 |
| `sft-api` | Spring Boot API (Java 17), image `$IMAGE_NAME/sim-flights-tracker`, port 8080 | `sim-flights-tracker-be`, develop at f141d7b (v26.11.7) |
| `sft-messaging` | Push notifications for ATC alerts (Node 24, Express, Firebase), image `$IMAGE_NAME/sft-messaging`, port 3000 | `sft-messaging`, main at 637d023 |
| `sft-web` | Landing site, privacy and terms (static HTML on nginx), image `$IMAGE_NAME/sft-web` | The API's `src/main/resources/static` |
| `sft-map-tiles` | Self-hosted vector map tiles (mbtileserver behind Caddy) | The app's `infra/map-tiles` |
| `sft-deploy` | Copies of the Kubernetes manifests: the API, messaging, the ingress and the HTTPRoute | The shared k8s repo |

To run it all on your own computer, see [Running locally](docs/running-locally.md).

Checks for everything: `make check-all` (Flutter analyze and tests, the API build and unit
tests, the messaging typecheck, and the sft-web image).

## CI

`.github/workflows/ci.yml` runs each project's checks when its folder changes.
`.github/workflows/images.yml` builds and pushes one image, run by hand from the Actions
tab with the tag; it needs the `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` repository secrets
and an `IMAGE_NAME` repository variable (the Docker Hub namespace).
The old Azure Pipelines (which deployed to the Hetzner VPS) stay in the old repos.

## Deploying

Argo CD still deploys from the shared k8s repo, not from `sft-deploy`: set the new image tag
there and push. `sft-deploy` holds copies for reference until the cluster reads from here.
`sft-deploy` is a Kustomize app: image names and versions are passed in when deploying (Argo CD
can set them), and the VPS address comes from a Secret. `sft-deploy/README.md` has the details.

## Moving to api.simflightstracker.com

Today www serves both the landing pages and the API from the one Spring Boot image.
The plan is api.simflightstracker.com for the API and `sft-web` on www:

1. Route api.simflightstracker.com to the API (HTTPRoute and Cloudflare tunnel).
2. Point `SFT_SERVER_URL` and `SFT_AUTH_RECIRECT_URL` in the app's `.env.production`, and
   `AUTH_REDIRECT_URL` in the API's manifest, at the new host, and ship an app release.
3. Deploy `sft-web` on www once the app versions still calling www are rare enough.
4. Remove the landing files from the API's `static/` folder.

## Secrets

None are committed: `key.properties`, keystores, every `.env` file, the MapTiler key, the
App Check debug token and the Mongo credentials stay out (see `.gitignore`). The Firebase
client configs (`google-services.json`, `firebase_options.dart`) are committed, as they were before.

## Contributing

Contributions and forks are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

The code is licensed under the [Apache License 2.0](LICENSE). The Sim Flights Tracker name and
logo, airline logos and bundled third-party data are not covered by it; [NOTICE](NOTICE) lists
them and their terms.
