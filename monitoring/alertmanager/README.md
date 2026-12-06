# Alertmanager

Alerts are defined in `monitoring/prometheus/values.yaml` under `additionalPrometheusRulesMap`.

The default receiver posts to `http://127.0.0.1:9099/webhook` as a local demo sink.

## Test a notification

1. Install the monitoring stack with `./scripts/setup-monitoring.sh`.
2. Run a local webhook listener, for example:

```bash
python -m http.server 9099
```

Or use [webhook.site](https://webhook.site) and update the Alertmanager webhook URL.

3. Trigger a test alert (for example scale a deployment to unavailable replicas, or stop a Kind worker container).
4. Confirm Alertmanager routed the notification to the configured receiver.

Defining an alert rule alone does **not** send a notification until a receiver is configured and the alert fires.
