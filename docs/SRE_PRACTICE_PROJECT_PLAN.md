# SRE Practice Project — Master Plan & Coaching Guide

**Role target:** Site Reliability Engineer (SRE)  
**Format:** End-to-end lab you build step by step — one phase at a time  
**Sample app:** A small **Order API** microservice (Java/Spring Boot + Postgres) deployed to local Kubernetes  
**Why not the portfolio app?** The portfolio is static + API; the Order API is simpler to break, roll back, and observe under load — closer to real SRE work.

---

## How to Use This Document

1. Read **Section 1** (software install) and install everything before Phase 1.
2. Work through **Section 2** (table of contents) **in order** — do not skip ahead.
3. After each phase, check the **Exit criteria** box before moving on.
4. When you reach **Section 4**, run the three deployment scenarios in sequence: success → failure → rollback.
5. Keep a **lab journal** (`docs/sre-lab/JOURNAL.md`) — notes, commands, screenshots, and what you learned.

**Coaching rule:** One phase per session (or per day). Reply with the phase number when you are ready and we will walk through it together with commands and checks.

---

## Section 1 — Software to Install

Install on **macOS** (your machine). Versions are minimum recommendations.

### 1.1 Core tools (required)

| # | Software | Purpose | Install |
|---|----------|---------|---------|
| 1 | **Homebrew** | Package manager | `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"` |
| 2 | **Git** | Version control | `brew install git` |
| 3 | **Docker Desktop** | Containers + optional built-in Kubernetes | [docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop/) |
| 4 | **kubectl** | Kubernetes CLI | `brew install kubectl` |
| 5 | **Helm** | Kubernetes package manager (Grafana, Prometheus, etc.) | `brew install helm` |
| 6 | **kind** *or* enable K8s in Docker Desktop | Local Kubernetes cluster | `brew install kind` **or** Docker Desktop → Settings → Kubernetes → Enable |
| 7 | **Java 21 (JDK)** | Run Spring Boot API | `brew install openjdk@21` |
| 8 | **Maven** | Build Java project | `brew install maven` |
| 9 | **Node.js 20 LTS** | Run Jenkins pipelines / scripts | `brew install node@20` |
| 10 | **curl / jq / httpie** | API smoke tests & JSON parsing | `brew install jq httpie` |

### 1.2 CI/CD & registry (required for pipeline phases)

| # | Software | Purpose | Install |
|---|----------|---------|---------|
| 11 | **Jenkins** (via Docker) | CI/CD orchestration — matches your work experience | See Phase 5; image: `jenkins/jenkins:lts` |
| 12 | **Local container registry** | Store images Jenkins builds | `docker run -d -p 5001:5000 --name registry registry:2` — on macOS, port **5000** is often taken by AirPlay Receiver; use **5001** on the host |

### 1.3 Observability — local stack (maps to Grafana / Splunk / Dynatrace at work)

| # | Software | Maps to at work | Install |
|---|----------|-----------------|---------|
| 13 | **Prometheus** | Metrics backend (like Quanta / internal metrics stores) | Helm chart in Phase 6 |
| 14 | **Grafana** | Dashboards — same tool you use at work | Helm chart in Phase 6 |
| 15 | **Loki + Promtail** *or* **Elasticsearch + Kibana** | Log aggregation — **Splunk concepts** locally | Helm (Loki stack) or Docker Compose (ELK) |
| 16 | **OpenTelemetry Collector** + **Jaeger** | Traces / APM — **Dynatrace concepts** locally | Helm or Docker in Phase 6 |

> **Splunk / Dynatrace / Quanta at work:** You will not install full enterprise Splunk or Dynatrace on a laptop. This lab uses **open-source equivalents** with the **same workflows**: search logs, build dashboards, trace requests, set alerts, triage incidents. When you practice here, mentally map: Loki → Splunk, Jaeger → Dynatrace, Prometheus → Quanta/metrics store.

### 1.4 Optional but strong for SRE interviews & real teams

| # | Software | Purpose | Install |
|---|----------|---------|---------|
| 17 | **Terraform** | Infrastructure as Code | `brew install terraform` |
| 18 | **Argo CD** | GitOps deployments to Kubernetes | Helm in Phase 9 |
| 19 | **k9s** | Terminal UI for Kubernetes | `brew install k9s` |
| 20 | **stern** | Tail logs from multiple pods | `brew install stern` |
| 21 | **k6** or **hey** | Load testing for SLO practice | `brew install k6` or `brew install hey` |
| 22 | **Lens** | Kubernetes GUI (optional) | [k8slens.dev](https://k8slens.dev/) |

### 1.5 Verify install (run after setup)

```bash
git --version
docker --version
kubectl version --client
helm version
java -version
mvn -version
node -version
kind version    # if using kind
```

**Exit criteria:** All commands print versions without errors. Docker Desktop is running.

---

## Section 2 — Table of Contents (Learning Path)

Work through these **in sequence**. Each phase builds on the previous one.

| Phase | Topic | What you will do | Tools covered |
|-------|--------|------------------|---------------|
| **0** | SRE mindset & lab setup | SLI/SLO vocabulary, folder structure, create cluster | kind/Docker K8s, kubectl |
| **1** | Sample application | Build Order API, health endpoints, intentional bug flag | Java, Spring Boot, Postgres, Docker |
| **2** | Containerize & local run | Dockerfile, docker-compose, smoke test script | Docker, curl |
| **3** | Kubernetes fundamentals | Deployments, Services, ConfigMaps, Secrets, probes | kubectl, Helm basics |
| **4** | Environments model | QA, Preprod, Prod namespaces + config per env | K8s namespaces, Kustomize or Helm values |
| **5** | CI with Jenkins | Build → test → image → push to registry | Jenkins, Maven, Docker, Git |
| **6** | Observability stack | Metrics, logs, traces, first dashboards | Prometheus, Grafana, Loki, Jaeger |
| **7** | CD pipeline & smoke tests | Promote QA → Preprod → Prod with gates | Jenkins, smoke test scripts |
| **8** | **Scenario A — Happy path** | Full green deploy, verify dashboards | All of the above |
| **9** | **Scenario B — Failed deploy** | Break deploy on purpose, detect, triage | Logs, metrics, alerts, kubectl |
| **10** | **Scenario C — Rollback** | Roll back to last good version, verify recovery | kubectl rollout, Jenkins, Git tags |
| **11** | Alerting & on-call simulation | Alert rules, notification flow, runbook | Grafana alerts, PagerDuty concepts |
| **12** | SLOs, error budget, load test | Define SLO, run k6, read burn rate | Prometheus, Grafana, k6 |
| **13** | Incident response & postmortem | Timeline, blameless postmortem template | Runbook, JOURNAL.md |
| **14** | *(Optional)* GitOps & IaC | Argo CD sync, Terraform for cluster add-ons | Argo CD, Terraform |

**Estimated time:** 2–4 weeks at 1–2 hours per phase (faster if full-time focus).

---

## Section 3 — Phase-by-Phase Coaching Guide

### Phase 0 — SRE mindset & lab setup

**Goals**
- Understand what an SRE does: reliability, automation, observability, incident response.
- Create repo folder: `sre-lab/` at project root (we will add this when you start Phase 1).
- Stand up a local Kubernetes cluster.

**Key concepts**
- **SLI** (indicator): e.g. % of successful HTTP requests.
- **SLO** (objective): e.g. 99.9% success over 30 days.
- **Error budget:** How much failure you can afford before stopping feature work to fix reliability.

**Tasks**
1. Create cluster: `kind create cluster --name sre-lab` (or enable Docker Desktop Kubernetes).
2. Verify: `kubectl get nodes` → `Ready`.
3. Create namespaces: `qa`, `preprod`, `prod`.
4. Read: Google SRE Book — Chapters 2 (SLOs) and 4 (monitoring) — skim only.

**Exit criteria**
- [ ] Cluster running
- [ ] Three namespaces exist
- [ ] You can explain SLI vs SLO in one sentence each

---

### Phase 1 — Sample application (Order API)

**Goals**
- Small REST API with endpoints SREs care about: health, readiness, metrics, and a business route.

**API design (we will implement together)**

| Endpoint | Purpose |
|----------|---------|
| `GET /actuator/health` | Liveness — is process up? |
| `GET /actuator/health/readiness` | Readiness — can it serve traffic? (DB connected) |
| `GET /actuator/prometheus` | Metrics for Prometheus |
| `GET /api/orders/{id}` | Sample business call |
| `POST /api/orders` | Create order |
| Env `FAIL_STARTUP=true` | **Intentional failure** for Scenario B |

**Tasks**
1. Scaffold Spring Boot app under `sre-lab/order-api/`.
2. Add Postgres dependency; readiness fails if DB is down.
3. Add feature flag env var for forced crash on startup (failure scenario).
4. Unit tests + one integration test.

**Exit criteria**
- [ ] App runs locally with `mvn spring-boot:run`
- [ ] Health endpoints return 200 when DB is up
- [ ] `FAIL_STARTUP=true` prevents pod from becoming Ready

---

### Phase 2 — Containerize & local run

**Goals**
- Same artifact runs on laptop and in Kubernetes.

**Tasks**
1. Write `Dockerfile` (multi-stage: Maven build → JRE runtime).
2. `docker-compose.yml`: API + Postgres for local dev.
3. Script `scripts/smoke-test.sh`: hit health + create order + get order.
4. Build image: `docker build -t order-api:local .`

**Exit criteria**
- [ ] `docker compose up` → smoke test passes
- [ ] Image size is reasonable (< 300 MB)

---

### Phase 3 — Kubernetes fundamentals

**Goals**
- Deploy Order API to cluster with production-like probes and resources.

**Kubernetes objects you will create**

```
Deployment  → pods (replicas)
Service     → ClusterIP / NodePort for access
ConfigMap   → non-secret config (env name, log level)
Secret      → DB password
Ingress     → optional HTTP routing (nginx ingress controller)
```

**Tasks**
1. Helm chart or plain YAML under `sre-lab/k8s/`.
2. Set **liveness** probe → `/actuator/health/liveness`.
3. Set **readiness** probe → `/actuator/health/readiness`.
4. Set CPU/memory requests and limits.
5. `kubectl apply` → `kubectl get pods -n qa`.

**Exit criteria**
- [ ] 2 replicas Running in `qa`
- [ ] Readiness fails when Postgres pod is stopped (you simulate DB outage)
- [ ] `kubectl describe pod` — you can read Events and probe failures

---

### Phase 4 — Environments (QA, Preprod, Prod)

**Goals**
- Mirror your real pipeline: same chart, different values per environment.

| Environment | Namespace | Replicas | Image tag source | Notes |
|-------------|-----------|----------|------------------|-------|
| QA | `qa` | 1 | `git-SHA` | Fast feedback |
| Preprod | `preprod` | 2 | release candidate | Smoke + integration |
| Prod | `prod` | 3 | tagged release | Stricter approvals |

**Tasks**
1. `values-qa.yaml`, `values-preprod.yaml`, `values-prod.yaml`.
2. Different resource limits per env (prod gets more).
3. Document promotion rules in `sre-lab/docs/PROMOTION.md`.

**Exit criteria**
- [ ] Same Helm chart deploys to all three namespaces
- [ ] You can explain why preprod exists (prod-like validation without customer impact)

---

### Phase 5 — CI with Jenkins

**Goals**
- Automate: checkout → test → build image → push to registry.

**Pipeline stages (Jenkinsfile)**

```
1. Checkout
2. Unit tests (mvn test)
3. Build JAR
4. Docker build & tag (commit SHA + build number)
5. Push to local registry (localhost:5001/order-api:SHA)
6. Archive test report
```

**Tasks**
1. Run Jenkins in Docker with Docker socket mounted (so Jenkins can build images).
2. Create multibranch or pipeline job pointing at your repo.
3. Credentials: registry URL (local), Git SSH/token.
4. First green build.

**Exit criteria**
- [ ] Push to `main` triggers build
- [ ] Failed test fails the pipeline (break a test once to verify)
- [ ] Image appears in local registry

---

### Phase 6 — Observability stack

**Goals**
- See metrics, logs, and traces in dashboards — same investigation flow as Splunk/Grafana/Dynatrace at work.

**Stack layout**

```text
Order API pods
    ├── metrics → Prometheus (scrape /actuator/prometheus)
    ├── logs    → Promtail → Loki → Grafana
    └── traces  → OpenTelemetry → Jaeger → Grafana

Grafana dashboards
    ├── RED: Rate, Errors, Duration (HTTP)
    ├── JVM: heap, GC, threads
    ├── Pod: CPU, memory (kube-state-metrics)
    └── Logs panel: error rate spike search
```

**Tasks**
1. `helm install prometheus` (kube-prometheus-stack includes Grafana).
2. Install Loki stack or ELK for logs.
3. Install Jaeger for traces; instrument Order API with OpenTelemetry.
4. Import/create dashboards:
   - **Service overview** (request rate, 5xx, latency p95)
   - **Pod health** (restarts, OOM, not Ready)
   - **Logs** — query like Splunk: `{app="order-api"} |= "ERROR"`

**Splunk ↔ Loki query cheat sheet**

| Splunk | Loki (LogQL) |
|--------|----------------|
| `index=app error` | `{app="order-api"} \|= "ERROR"` |
| `source=order-api status=500` | `{app="order-api"} \| json \| status="500"` |
| `transaction id=abc` | `{app="order-api"} \|= "abc"` |

**Dynatrace ↔ Jaeger workflow**
1. Find slow trace by service name.
2. Open trace waterfall — see which span failed.
3. Correlate with logs (same trace ID).

**Exit criteria**
- [ ] Grafana shows live request metrics when you `curl` the API
- [ ] You can find an ERROR log line in under 2 minutes
- [ ] One trace appears in Jaeger for a sample request

---

### Phase 7 — CD pipeline & smoke tests

**Goals**
- Full path: Jenkins deploys image to QA → smoke → Preprod → smoke → Prod (with manual approval for prod).

**Jenkins CD stages**

```
Deploy to QA        → helm upgrade --install order-api -n qa
Smoke test QA       → ./scripts/smoke-test.sh https://qa-url
Deploy to Preprod   → helm upgrade -n preprod
Smoke test Preprod  → ./scripts/smoke-test.sh https://preprod-url
Manual approval     → "Deploy to Prod?"
Deploy to Prod      → helm upgrade -n prod
Smoke test Prod     → ./scripts/smoke-test.sh https://prod-url
```

**Smoke test checks**
- HTTP 200 on `/actuator/health`
- HTTP 200 on readiness
- Create order → GET order returns same ID
- Response time < 2s (optional threshold)

**Exit criteria**
- [ ] Full pipeline deploys to QA automatically
- [ ] Failed smoke test stops promotion to next env
- [ ] Prod requires manual approval step

---

## Section 4 — Deployment Scenarios (Practice in This Order)

### Scenario A — Happy path (everything succeeds)

**Story:** Developer merges fix → CI green → CD promotes through QA → Preprod → Prod.

**Steps**
1. Merge good code; `FAIL_STARTUP` is false.
2. Watch Jenkins: all stages green.
3. Verify each environment:
   - `kubectl get pods -n qa|preprod|prod`
   - Run smoke tests manually once to learn the output.
4. Open Grafana:
   - Request rate increased after deploy
   - Error rate near 0%
   - No pod restarts
5. Check logs: no ERROR spikes.
6. **Document:** screenshot + 5-line summary in JOURNAL.md.

**What "good" looks like**

| Check | Expected |
|-------|----------|
| Jenkins | All stages green |
| Pods | All Ready, correct image tag |
| Smoke tests | Pass all envs |
| Grafana 5xx | ~0 |
| Grafana latency | Stable p95 |
| Logs | No new error patterns |

---

### Scenario B — Failed deployment (break on purpose)

**Story:** Bad image reaches QA — you detect, stop promotion, and triage like an on-call SRE.

**Ways we will break it (pick one per practice run)**

| Break type | How | What you should see |
|------------|-----|---------------------|
| **B1 — Crash on startup** | Deploy with `FAIL_STARTUP=true` | Pods CrashLoopBackOff; readiness never passes |
| **B2 — Bad image tag** | Deploy `order-api:does-not-exist` | ImagePullBackOff |
| **B3 — Failing smoke test** | Deploy version that returns 500 on POST | Pipeline stops at smoke; prod never touched |
| **B4 — DB down** | Scale Postgres to 0 | Readiness fails; traffic should not route to bad pods |
| **B5 — Resource exhaustion** | Set memory limit too low | OOMKilled; restart loop in Grafana |

**Your incident checklist (do this every time)**

```text
1. DETECT
   - Jenkins stage red? Alert fired? User report?
   - Which environment: QA only or did it reach prod?

2. ASSESS
   - kubectl get pods -n <env>
   - kubectl describe pod <pod> -n <env>   → Events
   - kubectl logs <pod> -n <env> --previous  → crash reason
   - Grafana: error rate, latency, restarts
   - Logs: first ERROR after deploy timestamp

3. MITIGATE (stop the bleeding)
   - If prod impacted: rollback immediately (Scenario C)
   - If only QA: leave broken for learning OR rollback
   - Do NOT promote to next environment

4. COMMUNICATE (practice)
   - Write 2-sentence status: impact, action taken

5. FIX FORWARD (after stable)
   - Fix code/config, new build, redeploy to QA first
```

**Exit criteria**
- [ ] You completed B1 and B3 at minimum
- [ ] You filled incident timeline in JOURNAL.md (detect → assess → mitigate)
- [ ] You can name which dashboard you opened first and why

---

### Scenario C — Rollback

**Story:** Bad deploy reached Preprod (or Prod). Restore last known good version.

**Rollback methods (learn all three)**

| Method | Command / action | When to use |
|--------|------------------|-------------|
| **Kubernetes rollout undo** | `kubectl rollout undo deployment/order-api -n preprod` | Fast; previous ReplicaSet still exists |
| **Helm rollback** | `helm rollback order-api <revision> -n preprod` | When Helm history is source of truth |
| **Redeploy old image tag** | Jenkins job with parameter `IMAGE_TAG=last-good-sha` | When undo history is gone |

**Steps**
1. Note current bad revision: `kubectl rollout history deployment/order-api -n preprod`
2. Roll back: `kubectl rollout undo deployment/order-api -n preprod`
3. Watch: `kubectl rollout status deployment/order-api -n preprod`
4. Run smoke test — must pass.
5. Grafana: error rate drops; pods stable.
6. **Verify prod was never updated** if failure stopped at preprod.

**Exit criteria**
- [ ] Rollback completes in < 5 minutes (your target)
- [ ] Smoke tests pass after rollback
- [ ] You recorded old vs new image tag in JOURNAL.md

---

## Section 5 — Dashboards & Tools Map (Your Experience → This Lab)

| You know at work | Role | This lab equivalent | Practice focus |
|------------------|------|---------------------|----------------|
| **Kubernetes** | Orchestration | kind / Docker Desktop K8s | Deployments, probes, rollout, namespaces |
| **Jenkins** | CI/CD | Jenkins in Docker | Jenkinsfile, stages, approvals |
| **CI/CD QA→Preprod→Prod** | Release flow | 3 namespaces + pipeline | Gates, smoke tests, no skip |
| **Splunk** | Logs | Loki + Grafana Logs | Search, filter by time, correlate with deploy |
| **Grafana** | Dashboards | Grafana (same) | RED metrics, alerts, annotations for deploys |
| **Dynatrace** | APM / traces | Jaeger + OpenTelemetry | Trace latency, failed spans |
| **Quanta metrics** | Metrics store | Prometheus | PromQL, counters, histograms, SLO queries |
| **Smoke tests** | Post-deploy validation | `smoke-test.sh` | Automate in Jenkins after each env |
| *(added)* **Prometheus** | Metrics | Included in lab | Alert rules, scrape config |
| *(added)* **Helm** | K8s packaging | order-api chart | Values per environment |
| *(added)* **PagerDuty** *(concept)* | On-call | Grafana alert → webhook log | Who gets paged, when |

---

## Section 6 — SRE Topics Checklist (Full Role Coverage)

Use this as a final self-audit after Phase 14.

| Topic | Covered in phase | Done |
|-------|------------------|------|
| Linux & shell scripting | All phases | ☐ |
| Networking (DNS, HTTP, ports, Ingress) | 3, 7 | ☐ |
| Containers & images | 2, 5 | ☐ |
| Kubernetes workloads & networking | 3, 4 | ☐ |
| CI: build, test, artifact | 5 | ☐ |
| CD: promote, gates, approvals | 7 | ☐ |
| Smoke & integration tests | 2, 7, 8 | ☐ |
| Metrics (RED, USE, PromQL) | 6, 12 | ☐ |
| Logging (structured, correlation IDs) | 6 | ☐ |
| Tracing / APM | 6 | ☐ |
| Dashboards (Grafana) | 6, 8 | ☐ |
| Alerting & noise control | 11 | ☐ |
| Incident response | 9, 13 | ☐ |
| Rollback & recovery | 10 | ☐ |
| SLIs, SLOs, error budgets | 0, 12 | ☐ |
| Capacity & load testing | 12 | ☐ |
| Runbooks & postmortems | 13 | ☐ |
| Security basics (secrets, not in logs) | 3 | ☐ |
| GitOps *(optional)* | 14 | ☐ |
| Infrastructure as Code *(optional)* | 14 | ☐ |

---

## Section 7 — Repo Structure (Created as You Progress)

```text
sre-lab/
├── order-api/                 # Spring Boot application
│   ├── src/
│   ├── Dockerfile
│   └── pom.xml
├── k8s/
│   └── order-api/             # Helm chart
│       ├── Chart.yaml
│       ├── values-qa.yaml
│       ├── values-preprod.yaml
│       └── values-prod.yaml
├── jenkins/
│   └── Jenkinsfile
├── observability/
│   ├── prometheus-values.yaml
│   ├── loki-values.yaml
│   └── grafana-dashboards/
├── scripts/
│   ├── smoke-test.sh
│   ├── deploy-env.sh
│   └── break-deploy.sh        # failure scenario helper
└── docs/
    ├── PROMOTION.md
    ├── RUNBOOK.md
    └── POSTMORTEM-TEMPLATE.md
```

---

## Section 8 — Coaching Schedule (What to Say When Ready)

Reply in chat with:

> **"Start Phase N"**

We will do **only that phase** together: commands, files, verification, and troubleshooting.

| Session | Phase | Duration |
|---------|-------|----------|
| 1 | Phase 0 — Cluster & namespaces | ~45 min |
| 2 | Phase 1 — Order API code | ~1–2 hr |
| 3 | Phase 2 — Docker & smoke test | ~1 hr |
| 4 | Phase 3 — K8s deploy | ~1–2 hr |
| 5 | Phase 4 — QA/Preprod/Prod | ~1 hr |
| 6 | Phase 5 — Jenkins CI | ~1–2 hr |
| 7 | Phase 6 — Observability | ~2 hr |
| 8 | Phase 7 — CD pipeline | ~1–2 hr |
| 9 | Phase 8 — Scenario A (success) | ~45 min |
| 10 | Phase 9 — Scenario B (failure) | ~1 hr |
| 11 | Phase 10 — Scenario C (rollback) | ~45 min |
| 12+ | Phases 11–14 | As needed |

---

## Section 9 — Quick Reference Commands (Bookmark)

```bash
# Cluster
kind create cluster --name sre-lab
kubectl get nodes
kubectl get pods -A

# Deploy
helm upgrade --install order-api ./sre-lab/k8s/order-api -n qa -f values-qa.yaml
kubectl rollout status deployment/order-api -n qa

# Debug failure
kubectl get pods -n qa
kubectl describe pod <name> -n qa
kubectl logs <name> -n qa --previous
stern order-api -n qa

# Rollback
kubectl rollout undo deployment/order-api -n preprod
kubectl rollout history deployment/order-api -n preprod

# Smoke test
./sre-lab/scripts/smoke-test.sh http://localhost:8080
```

---

## Next Step

1. Install software from **Section 1**.
2. Run the verify commands.
3. Message: **"Start Phase 0"** — we will create the cluster and namespaces together.

---

*Document version: 1.0 — SRE Practice Project Plan*
