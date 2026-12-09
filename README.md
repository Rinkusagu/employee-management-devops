# Employee Management System — Full-Stack CI/CD, GitOps, and Kubernetes Monitoring

Developed a full-stack Employee Management System using Next.js, TypeScript, Python FastAPI, and PostgreSQL in a single GitHub monorepo. Implemented automated CI with GitHub Actions, code-quality and container-security checks using SonarQube and Trivy, Docker image publishing, and GitOps-based Kubernetes delivery using Helm and Argo CD on a three-node Kind cluster. Integrated Prometheus, Grafana, and Alertmanager for monitoring and alerting.

## Repository

Single GitHub repository: **`employee-management-devops`**

```
frontend/     Next.js + TypeScript UI
backend/      FastAPI REST API
database/     SQL migrations
deploy/       Helm charts + Argo CD Applications (GitOps)
kind/         1 control-plane + 2 workers Kind config
monitoring/   Prometheus / Grafana / Alertmanager config
.github/      Separate frontend and backend CI workflows
```

## Secrets policy

- Copy `.env.example` → `.env` (and `frontend/.env`, `backend/.env`) for local use.
- Root `.gitignore` ignores all real `.env` files — **never push secrets to GitHub**.
- CI secrets (Docker Hub, SonarQube, Git write token) live in **GitHub Actions Secrets**.

Verify before push:

```bash
git check-ignore -v .env backend/.env frontend/.env
```

## Local application (phases 1–6)

### Backend

```bash
cd backend
python -m venv .venv
# Windows: .\.venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
# Start PostgreSQL (or use docker compose db service)
uvicorn app.main:app --reload --port 8000
```

Default admin: `admin` / `admin123`

API docs: http://localhost:8000/docs

### Frontend

```bash
cd frontend
cp .env.example .env
npm install
npm run dev
```

Open http://localhost:3000

### Full stack with Docker Compose

```bash
cp .env.example .env
docker compose up --build
```

- Frontend: http://localhost:3000  
- Backend: http://localhost:8000  
- Postgres: localhost:5432  

## Pages

1. Login  
2. Dashboard (totals, department summary, recent employees)  
3. Employee list (search, filter, edit, delete)  
4. Add employee  
5. Employee details  

## Kind + GitOps (phases 8–13)

Kind topology: **1 control-plane + 2 workers** (`kind/kind-config.yaml`).

Recommended Docker Desktop resources: **at least 4 CPUs and 8 GB RAM**.

```powershell
# Windows
.\scripts\setup-kind.ps1
```

```bash
# macOS/Linux
./scripts/setup-kind.sh
```

The setup script:

1. Creates the three-node Kind cluster  
2. Installs ingress-nginx and Argo CD  
3. Builds and loads backend, frontend, and Postgres images  
4. Installs Helm charts into the `application` namespace  

Then:

1. On Windows, start URL forwards: `.\scripts\port-forward-app.ps1`  
   (Kind `hostPort` mapping often hangs on Docker Desktop/WSL; port-forward is the reliable path.)  
2. Optional named host: `.\scripts\add-hosts-ems.ps1` (Administrator), then use `http://ems.local:8088`  
3. Optional GitOps: set `repoURL` in `deploy/argocd/application.yaml`, then `kubectl apply -f deploy/argocd/application.yaml`  
4. Optional monitoring: `.\scripts\setup-monitoring.ps1` or `./scripts/setup-monitoring.sh`  

**Invariant:** GitHub Actions updates image tags in `deploy/`; Argo CD is the only deployer from CI (no `kubectl apply` from CI).

### Check URLs

| Service | URL | Login |
|---------|-----|-------|
| App UI | http://localhost:8088 | `admin` / `admin123` |
| App UI (named) | http://ems.local:8088 | `admin` / `admin123` |
| API health | http://localhost:8088/health | — |
| API metrics | http://localhost:8088/metrics | — |
| Argo CD | https://localhost:8080 | `admin` / (initial secret) |
| Grafana | http://localhost:3001 | `admin` / `admin` |
| Prometheus | http://localhost:9090 | — |

```powershell
.\scripts\port-forward-app.ps1
.\scripts\add-hosts-ems.ps1   # Administrator PowerShell, optional

kubectl -n monitoring port-forward svc/grafana-lite 3001:80
kubectl -n monitoring port-forward svc/kube-prometheus-stack-prometheus 9090:9090
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}"
```

## Monitoring (phases 14–15)

```powershell
.\scripts\setup-monitoring.ps1
```

```bash
./scripts/setup-monitoring.sh
```

- Grafana admin password: `admin` (from values)
- Sample alerts: node NotReady, crash loops, unavailable replicas, backend down
- Configure a real Alertmanager receiver — see `monitoring/alertmanager/README.md`

## CI/CD

| Workflow | Triggers | Steps |
|----------|----------|-------|
| `frontend-ci.yml` | `frontend/**` | lint, test, build, Sonar (optional), Docker, Trivy, push, bump `deploy/` tag |
| `backend-ci.yml` | `backend/**` | lint, test, Sonar (optional), Docker, Trivy, push, bump `deploy/` tag |

Required GitHub Secrets:

- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`
- `SONAR_TOKEN` (optional until Sonar is configured)
- `GIT_WRITE_TOKEN` (optional PAT if default token cannot push tag commits)

Optional repo variable: `SONAR_HOST_URL`

Image tags use the first 12 characters of the Git commit SHA. Tag commits include `[skip ci]` to avoid loops.

## Change impact

| Change | Impact |
|--------|--------|
| Frontend code | Frontend CI → FE image tag → Argo CD rolls frontend |
| Backend code | Backend CI → BE image tag → Argo CD rolls backend |
| Helm values in `deploy/` | Argo CD syncs cluster state |
| Kind config | Cluster capacity; may reinstall Argo CD/monitoring |
| Sonar/Trivy gates | Whether images are published |

## Demo scenarios

1. Add/edit/delete employees via UI; verify in PostgreSQL.  
2. Push frontend-only vs backend-only changes; watch the matching workflow.  
3. Fail a test and confirm CI stops.  
4. Review SonarQube / Trivy output.  
5. Manually edit a managed K8s resource → Argo CD self-heals.  
6. Stop one Kind worker container → observe scheduling/recovery.  
7. Fire a Prometheus alert → verify Alertmanager routing.  

## License

MIT (portfolio / learning project)
