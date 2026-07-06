# Jenkins CI — SRE Lab (Phase 5)

Automates: **checkout → test → build JAR → Docker image → push to local registry**.

## Start Jenkins

From project root:

```bash
cd /Users/aishwaryachintaluru/Vinay-moguloju-portfolio
./sre-lab/scripts/start-jenkins.sh
```

- **Jenkins UI:** http://localhost:8081
- **Registry:** http://localhost:5001

## One-time Jenkins setup

1. Open http://localhost:8081
2. Unlock Jenkins:
   ```bash
   docker exec sre-lab-jenkins cat /var/jenkins_home/secrets/initialAdminPassword
   ```
3. Install **suggested plugins**
4. Create admin user (any username/password for local lab)

## Create the pipeline job

1. **New Item** → name: `order-api-ci` → **Pipeline** → OK
2. Under **Pipeline**:
   - **Definition:** Pipeline script from SCM
   - **SCM:** Git
   - **Repository URL:** your GitHub repo URL for this project
   - **Credentials:** add if private repo
   - **Branch:** `*/master` or `*/main`
   - **Script Path:** `sre-lab/jenkins/Jenkinsfile`
3. **Save** → **Build Now**

## Pipeline stages

| Stage | What it does |
|-------|----------------|
| Checkout | Pull code from Git |
| Start Postgres | Docker Compose postgres for integration tests |
| Tests | `mvn test` |
| Build JAR | `mvn package` |
| Docker Build & Push | `docker build` → push to `localhost:5001/order-api:<sha>-<build>` |
| Archive Test Report | JUnit results in Jenkins UI |

## Verify success

```bash
curl http://localhost:5001/v2/_catalog
# should list order-api
```

## Troubleshooting

### `docker push` denied / HTTPS error

Docker Desktop → **Settings** → **Docker Engine** → add:

```json
"insecure-registries": ["localhost:5001"]
```

Apply & restart Docker.

### Tests fail — Postgres not ready

Re-run build. Pipeline waits for Postgres before `mvn test`.

### Port 8081 in use

Change Jenkins port in `sre-lab/jenkins/docker-compose.yml`.

## Stop Jenkins

```bash
docker compose -f sre-lab/jenkins/docker-compose.yml down
```
