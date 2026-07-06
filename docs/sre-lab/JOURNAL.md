# SRE Lab Journal

Notes, commands, screenshots, and lessons from each phase.

---

## Phase 0 — SRE mindset & lab setup

**Date:** 2025-06-25  
**Status:** Complete

### Cluster

- **Provider:** Docker Desktop Kubernetes
- **Context:** `docker-desktop`
- **Version:** v1.36.1
- **Nodes:** 1 control-plane + 9 workers (all Ready)

### Namespaces created

| Namespace | Purpose |
|-----------|---------|
| `qa` | Fast feedback, first deploy target |
| `preprod` | Prod-like validation before release |
| `prod` | Production simulation (local lab) |

### Key concepts (one-liners)

- **SLI:** A measurable signal of reliability (e.g. % of HTTP 2xx responses).
- **SLO:** A target for that signal (e.g. 99.9% success over 30 days).
- **Error budget:** How much unreliability you can afford before pausing features to fix reliability.

### Commands used

```bash
kubectl cluster-info
kubectl get nodes
kubectl create namespace qa
kubectl create namespace preprod
kubectl create namespace prod
kubectl get namespaces
```

### Exit criteria

- [x] Cluster running
- [x] Three namespaces exist (`qa`, `preprod`, `prod`)
- [x] Can explain SLI vs SLO in one sentence each

---

## Phase 1 — Sample application

**Date:** 2025-06-25  
**Status:** Complete

### What we built

- Spring Boot **Order API** at `sre-lab/order-api/`
- Postgres on port **5433** via `docker compose up -d`
- Endpoints: health, readiness, prometheus, create/get orders
- `FAIL_STARTUP=true` crashes app on purpose (Scenario B1)

### Run locally

```bash
cd sre-lab/order-api
docker compose up -d
export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
mvn spring-boot:run
```

### Verify endpoints

```bash
curl http://localhost:8080/actuator/health
curl http://localhost:8080/actuator/health/readiness
curl http://localhost:8080/actuator/prometheus | head
http POST http://localhost:8080/api/orders productName="SRE Widget" quantity:=2
```

### Test failure scenario

```bash
FAIL_STARTUP=true mvn spring-boot:run
# App exits with: Intentional startup failure: FAIL_STARTUP=true
```

### Exit criteria

- [x] App runs locally with `mvn spring-boot:run`
- [x] Health endpoints return 200 when DB is up
- [x] `FAIL_STARTUP=true` prevents startup
- [x] Unit tests + integration tests pass (`mvn test`)

---

## Phase 2 — Containerize & local run

**Date:** 2025-07-05  
**Status:** Complete

### What we built

| File | Purpose |
|------|---------|
| `Dockerfile` | Multi-stage build: Maven compiles app, slim JRE image runs it |
| `docker-compose.yml` | Runs **Postgres + Order API** together on one network |
| `sre-lab/scripts/smoke-test.sh` | Post-deploy checks: liveness, readiness, create/get order, metrics |

### One-command startup

```bash
cd sre-lab/order-api
docker compose up -d --build
```

### Smoke test (what Jenkins will run later)

```bash
./sre-lab/scripts/smoke-test.sh http://localhost:8080
```

### Useful commands

```bash
docker compose ps                    # see status (healthy / unhealthy)
docker compose logs -f order-api     # tail app logs
docker compose down                  # stop everything
docker images order-api:local        # image size ~390MB (normal for Java)
```

### What changed from Phase 1

| Phase 1 | Phase 2 |
|---------|---------|
| `docker compose` = Postgres only | `docker compose` = Postgres **+** API |
| `mvn spring-boot:run` on laptop | API runs **inside Docker** (same as K8s/Jenkins will use) |
| Manual curl checks | Automated `smoke-test.sh` |

### Exit criteria

- [x] `docker compose up` → smoke test passes
- [x] Image built as `order-api:local` (~390MB — Java apps are larger than Node/Python)
- [x] Container healthcheck uses `/actuator/health/readiness`

---

## Phase 3 — Kubernetes fundamentals

**Date:** 2025-07-05  
**Status:** Chart ready — deploy when Kubernetes is enabled

### What we built

Helm chart at `sre-lab/k8s/order-api/`:

| Kubernetes object | Purpose |
|-------------------|---------|
| **Deployment** (order-api) | 2 replicas with liveness + readiness probes |
| **Deployment** (postgres) | Database for the API |
| **Service** (NodePort 30080) | Access API from laptop |
| **Service** (ClusterIP) | Internal Postgres DNS |
| **ConfigMap** | DB URL, username, log level, `FAIL_STARTUP` |
| **Secret** | DB password |

### Deploy to `qa` namespace

**Prerequisite:** Docker Desktop → Settings → Kubernetes → **Enable** (wait until green “Kubernetes running”).

```bash
# 1. Confirm cluster
kubectl config use-context docker-desktop
kubectl get nodes

# 2. Build image (if not already built)
cd sre-lab/order-api
docker compose build order-api

# 3. Deploy with Helm
./sre-lab/scripts/deploy-qa.sh qa

# 4. Smoke test via NodePort
./sre-lab/scripts/smoke-test.sh http://localhost:30080
```

### Practice: DB outage (readiness fails)

```bash
./sre-lab/scripts/simulate-db-outage.sh qa
```

Watch pods go **Not Ready** when Postgres is scaled to 0, then recover when restored.

### Key commands to learn

```bash
kubectl get pods -n qa
kubectl describe pod <pod-name> -n qa    # Events show probe failures
kubectl logs <pod-name> -n qa
kubectl get svc -n qa
```

### Probes configured

| Probe | Path | Meaning |
|-------|------|---------|
| Liveness | `/actuator/health/liveness` | Restart pod if process is stuck |
| Readiness | `/actuator/health/readiness` | Stop sending traffic if DB is down |

### Exit criteria

- [x] 2 replicas Running in `qa` (later tuned to 1 via values-qa.yaml)
- [x] Smoke test passes via port-forward
- [~] DB outage practice — **skipped**
- [x] Deploy scripts and Helm chart working

---

## Phase 4 — Environments (QA, Preprod, Prod)

**Date:** 2025-07-05  
**Status:** Ready to deploy

### What we built

| File | Purpose |
|------|---------|
| `values-qa.yaml` | 1 replica, smaller resources |
| `values-preprod.yaml` | 2 replicas, medium resources |
| `values-prod.yaml` | 3 replicas, largest resources |
| `deploy-env.sh` | Deploy any environment with one command |
| `docs/PROMOTION.md` | QA → Preprod → Prod promotion rules |

### Deploy each environment

From project root:

```bash
cd /Users/aishwaryachintaluru/Vinay-moguloju-portfolio

./sre-lab/scripts/deploy-env.sh qa
./sre-lab/scripts/deploy-env.sh preprod
./sre-lab/scripts/deploy-env.sh prod
```

### Verify (one env at a time)

```bash
# Terminal 1
./sre-lab/scripts/port-forward-qa.sh preprod

# Terminal 2
kubectl get pods -n preprod
./sre-lab/scripts/smoke-test.sh http://localhost:8080
```

### Why preprod exists

QA is fast and small. Preprod is **closer to prod** (more replicas, more CPU/RAM) so you catch issues **before** prod — without customer impact.

### Exit criteria

- [ ] Deployed to `qa`, `preprod`, and `prod`
- [ ] Replica counts: qa=1, preprod=2, prod=3
- [ ] Smoke test passes in at least one env via port-forward

---

## Phase 5 — CI with Jenkins

**Date:** 2025-07-05  
**Status:** Ready to start

### What we built

| File | Purpose |
|------|---------|
| `sre-lab/jenkins/Jenkinsfile` | CI pipeline: test → build → docker push |
| `sre-lab/jenkins/docker-compose.yml` | Jenkins on http://localhost:8081 |
| `sre-lab/jenkins/Dockerfile` | Jenkins + Docker + Maven + Java 21 |
| `sre-lab/scripts/start-jenkins.sh` | Start registry + Jenkins |

### Step 1 — Start Jenkins

```bash
cd /Users/aishwaryachintaluru/Vinay-moguloju-portfolio
./sre-lab/scripts/start-jenkins.sh
```

### Step 2 — First-time UI setup

1. Open http://localhost:8081
2. Unlock password:
   ```bash
   docker exec sre-lab-jenkins cat /var/jenkins_home/secrets/initialAdminPassword
   ```
3. Install suggested plugins, create admin user

### Step 3 — Create pipeline job

- **New Item** → `order-api-ci` → **Pipeline**
- **Pipeline script from SCM** → Git → your repo URL
- **Script Path:** `sre-lab/jenkins/Jenkinsfile`
- **Build Now**

### Step 4 — Verify image in registry

```bash
curl http://localhost:5001/v2/_catalog
```

### Exit criteria

- [ ] Jenkins running at :8081
- [ ] Pipeline job created
- [ ] Green build pushes `order-api` image to localhost:5001

See full guide: `sre-lab/jenkins/README.md`

---

## Phase 6 — Observability stack

*Not started yet.*
