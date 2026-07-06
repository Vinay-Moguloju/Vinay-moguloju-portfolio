# Release promotion rules — SRE lab

Same Helm chart (`sre-lab/k8s/order-api/`) deploys to every environment.
Only **values** change per environment.

## Environments

| Environment | Namespace | Replicas | NodePort | Purpose |
|-------------|-----------|----------|----------|---------|
| **QA** | `qa` | 1 | 30080 | Fast feedback after every build |
| **Preprod** | `preprod` | 2 | 30081 | Prod-like check before customers see it |
| **Prod** | `prod` | 3 | 30082 | Live traffic (simulated locally) |

## Promotion flow (matches real CI/CD)

```text
Build image  →  Deploy QA  →  Smoke test  →  Deploy Preprod  →  Smoke test  →  Approve  →  Deploy Prod  →  Smoke test
```

**Rules:**
1. Never skip an environment.
2. Smoke test must pass before promoting to the next env.
3. Prod requires manual approval (Jenkins gate in Phase 7).
4. Same image tag promoted across envs (in the lab: `order-api:local`; later: git SHA).

## Deploy commands

From project root: `/Users/aishwaryachintaluru/Vinay-moguloju-portfolio`

```bash
./sre-lab/scripts/deploy-env.sh qa
./sre-lab/scripts/deploy-env.sh preprod
./sre-lab/scripts/deploy-env.sh prod
```

## Why preprod exists

Preprod mirrors production (more replicas, stricter resources, integration tests) **without** affecting real users. It catches issues that QA might miss because QA is smaller and faster, not identical to prod.

## Rollback (preview for Phase 10)

```bash
kubectl rollout undo deployment/order-api -n preprod
helm rollback order-api -n preprod
```
