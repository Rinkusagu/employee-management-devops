# Employee Management System — Full-Stack CI/CD, GitOps, and Kubernetes Monitoring

Full-stack Employee Management System (Next.js, FastAPI, PostgreSQL) with GitHub Actions CI, Helm + Argo CD GitOps, and Prometheus/Grafana on a three-node Kind cluster.

## Repository layout

```
frontend/     Next.js + TypeScript UI
backend/      FastAPI REST API
database/     SQL migrations
deploy/       Helm charts + Argo CD Application
kind/         1 control-plane + 2 workers
monitoring/   Prometheus (lean Kind values) + grafana-lite + Kind pods dashboard
.github/      Frontend and backend CI workflows
scripts/      Kind / monitoring / port-forward helpers
```

## Secrets policy

- Copy `.env.example` → `.env` (and `frontend/.env`, `backend/.env`) for local use.
- Root `.gitignore` ignores real `.env` files — **never push secrets**.
- CI secrets live in **GitHub Actions Secrets**.

## Local app (phases 1–6)

### Backend

```bash
cd backend
# Use Python 3.12 (matches CI). Python 3.15 may fail to build pydantic.
python -m venv .venv
# Windows: .\.venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```

Login: `admin` / `admin123` — docs: http://localhost:8000/docs

### Frontend

```bash
cd frontend
cp .env.example .env
npm install
npm run dev
```

Open http://localhost:3000

### Docker Compose

```bash
cp .env.example .env
docker compose up --build
```

## Kind + GitOps (phases 8–13)

Topology: **1 control-plane + 2 workers** (`kind/kind-config.yaml`). Prefer **4+ CPUs and 6–8 GB RAM** in Docker Desktop.

```powershell
.\scripts\setup-kind.ps1
.\scripts\setup-monitoring.ps1
.\scripts\port-forward-all.ps1
```

```bash
./scripts/setup-kind.sh
./scripts/setup-monitoring.sh
```

Optional: Administrator `.\scripts\add-hosts-ems.ps1` for `http://ems.local:8088`.  
Optional GitOps: set `repoURL` in `deploy/argocd/application.yaml`, then `kubectl apply -f deploy/argocd/application.yaml`.

**Invariant:** CI updates image tags in `deploy/`; Argo CD deploys from Git (no `kubectl apply` from CI).

### URLs (after port-forward)

| Service | URL | Login |
|---------|-----|-------|
| App | http://localhost:8088 | `admin` / `admin123` |
| Argo CD | https://localhost:8080 | `admin` / `admin123` (Advanced → Continue past cert warning) |
| Grafana | http://localhost:3001 | `admin` / `admin` → **Kind Cluster - All Pods** |
| Prometheus | http://localhost:9090 | — |

Grafana shows **all Kind pods** (filter by namespace), phases, restarts, CPU/memory, deployments, and EMS API rate.

## Monitoring

Kind stack is intentionally lean:

- Prometheus + kube-state-metrics + operator
- `monitoring/grafana-lite.yaml` (not chart Grafana)
- Alertmanager and node-exporter **disabled** (re-enable when Docker has more RAM)

```powershell
.\scripts\setup-monitoring.ps1
```

Prometheus Alerts UI: **Inactive = healthy** (condition not met). **Firing = problem detected**.  
EMS rules (`KubeNodeNotReady`, `KubePodCrashLooping`, `BackendHealthCheckFailed`, …) stay Inactive while the cluster/app is OK.

## CI/CD

| Workflow | Triggers | Steps |
|----------|----------|-------|
| `frontend-ci.yml` | `frontend/**` | lint, test, build, Sonar (optional), Docker, Trivy, push, bump tag |
| `backend-ci.yml` | `backend/**` | lint, test, Sonar (optional), Docker, Trivy, push, bump tag |

Secrets: `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`, optional `SONAR_TOKEN`, `GIT_WRITE_TOKEN`.

## License

MIT (portfolio / learning project)
