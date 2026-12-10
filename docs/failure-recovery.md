# Failure and recovery drills (Kind)

Optional demos after the stack is up (`setup-kind` + `setup-monitoring` + port-forwards).

## 1. Argo CD self-heal

Requires Argo Applications applied with your real `repoURL` (see `deploy/argocd/application.yaml`).

1. `kubectl -n application scale deployment employee-backend --replicas=5`
2. Wait for Argo CD auto-sync / self-heal.
3. Confirm replicas return to the Git-declared value.

## 2. Kind worker unavailable

1. `docker ps` and note a worker (`ems-cluster-worker` or `ems-cluster-worker2`).
2. `docker stop <worker-container>`
3. Observe `kubectl get nodes` and pod rescheduling.
4. `docker start <worker-container>` and confirm recovery.

## 3. Prometheus alerts

Alertmanager is disabled on lean Kind. Use Prometheus UI:

1. Open http://localhost:9090/alerts
2. Scale a deployment unavailable or stop a scrape target briefly.
3. Confirm `DeploymentReplicasUnavailable` / `BackendHealthCheckFailed` fire.
4. Watch pods in Grafana → **Kind Cluster — All Pods**.

## Known limitations

- Local Kind only; not a cloud production cluster.
- PostgreSQL runs in-cluster with a PVC — back up before destructive experiments.
- SonarQube CI steps skip until `SONAR_HOST_URL` / `SONAR_TOKEN` are set.
