# Failure and recovery tests

Record results here after running demos on the Kind cluster.

## 1. Argo CD self-heal

1. `kubectl -n application scale deployment employee-backend --replicas=5`
2. Wait for Argo CD auto-sync / self-heal.
3. Confirm replicas return to the Git-declared value.

Result: _pending_

## 2. Kind worker unavailable

1. `docker ps` and note a worker container (`ems-cluster-worker` or `ems-cluster-worker2`).
2. `docker stop <worker-container>`
3. Observe `kubectl get nodes` and pod rescheduling.
4. `docker start <worker-container>` and confirm recovery.

Note: this simulates node unavailability, not physical hardware failure.

Result: _pending_

## 3. Alertmanager notification

1. Configure a real webhook/email receiver (see `monitoring/alertmanager/README.md`).
2. Trigger `DeploymentReplicasUnavailable` or stop a scrape target.
3. Confirm the notification arrives.

Result: _pending_

## Known limitations

- Local Kind only; not a cloud production cluster.
- PostgreSQL runs in-cluster with a PVC — back up before destructive experiments.
- SonarQube steps are skipped until `SONAR_HOST_URL` / `SONAR_TOKEN` are configured.
