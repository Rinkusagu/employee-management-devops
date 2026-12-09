# Argo CD setup notes

`scripts/setup-kind.ps1` / `scripts/setup-kind.sh` already install the Helm charts locally for Kind demos.

To switch to GitOps sync from GitHub:

1. Update `application.yaml` `repoURL` to your GitHub fork.
2. Apply the Applications:

```bash
kubectl apply -f deploy/argocd/application.yaml
```

If the remote is private, configure an Argo CD repository secret with a GitHub PAT.
