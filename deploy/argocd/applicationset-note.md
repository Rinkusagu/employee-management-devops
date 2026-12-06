# Argo CD setup notes

For local Kind demos you can also apply charts individually:

```bash
kubectl create namespace application
helm upgrade --install postgresql deploy/helm/postgresql -n application
helm upgrade --install employee-backend deploy/helm/employee-backend -n application
helm upgrade --install employee-frontend deploy/helm/employee-frontend -n application
```

Update `application.yaml` `repoURL` to your GitHub fork before registering with Argo CD.

If the remote is private, configure an Argo CD repository secret with a GitHub PAT.
