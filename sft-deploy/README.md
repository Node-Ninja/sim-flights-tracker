# sft-deploy

The Sim Flights Tracker Kubernetes manifests, as a Kustomize app. Argo CD still deploys from
the shared k8s repo; these are kept here until the cluster reads from this repo.

Nothing account-specific is committed: the image names and versions are passed in at deploy
time, and the database VPS's SSH user and address come from a Secret.

## Images

The manifests use the bare names `sim-flights-tracker` and `sft-messaging`. Kustomize swaps in
the full name and tag. With Argo CD, set them on the Application:

```yaml
spec:
  source:
    repoURL: https://github.com/Node-Ninja/sim-flights-tracker.git
    targetRevision: master
    path: sft-deploy
    kustomize:
      images:
        - sim-flights-tracker=<IMAGE_NAME>/sim-flights-tracker:v26.11.7
        - sft-messaging=<IMAGE_NAME>/sft-messaging:v26.5.1
```

or from the command line (this changes the live Application; if the Application itself is in
git, change it there instead, or Argo CD will put it back):

```sh
argocd app set sim-flights-tracker \
  --kustomize-image sim-flights-tracker=$IMAGE_NAME/sim-flights-tracker:v26.11.7
```

To deploy a new version, change the tag there. Rolling back is setting the previous tag.

Without Argo CD:

```sh
cd sft-deploy
kustomize edit set image sim-flights-tracker=$IMAGE_NAME/sim-flights-tracker:v26.11.7 \
  sft-messaging=$IMAGE_NAME/sft-messaging:v26.5.1
kubectl apply -k .
git checkout kustomization.yaml   # keep the names out of git
```

## The Mongo tunnel

Both pods have a sidecar that opens an SSH tunnel to MongoDB on the database VPS. It reads
`MONGO_VPS_USER` and `MONGO_VPS_HOST` from the `mongo-vps` Secret, which has to exist in the
`services` namespace before the pods start:

```sh
kubectl -n services create secret generic mongo-vps \
  --from-literal=MONGO_VPS_USER=... --from-literal=MONGO_VPS_HOST=...
```

The SSH key comes from the existing `vps-ssh-key` Secret, as before.
