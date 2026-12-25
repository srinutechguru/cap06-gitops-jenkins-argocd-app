What This Project Is & Real-Time Use Cases
What it does: Decouples Continuous Integration from Continuous Delivery. Jenkins runs tests, SonarQube SAST, multi-stage Docker builds, Trivy CVE scanning, pushes immutable tags to Docker Hub (srinutechguru/cap06-gitops-app:v1.0.x), and commits the updated tag to k8s/overlays/dev/kustomization.yaml with [skip ci]. ArgoCD watches Git and reconciles all 6 namespaces (cap06-dev → cap06-prod) with automated drift detection and self-healing.

Real-Time Use Cases:

Zero-kubeconfig enterprise CI servers (Jenkins never touches production Kubernetes API tokens).

Auditable Git-based promotion history (dev → qa → perf → uat → pre-prod → prod) via Pull Requests.

Instant, traceable rollbacks using git revert with automatic cluster self-healing.

Standardized Helm-based ArgoCD provisioning on AWS EKS via Terraform.


Local (feature branch -> main) ──▶ GitHub (srinutechguru/cap06-gitops-jenkins-argocd-app)
                                            │
                                            ▼ (Webhook / Poll)
                              Jenkins Controller (:8080) [CI ONLY]
  ┌─────────────────────────────────────────┼─────────────────────────────────────────┐
  │ 1. Checkout & Unit Tests                │ 2. SonarQube SAST (:9000) + Quality Gate│
  │ 3. Multi-Stage Docker Build + Trivy     │ 4. Push to Docker Hub (srinutechguru/*) │
  │ 5. Update kustomization.yaml image tag  │ 6. git commit [skip ci] & push to main  │
  └─────────────────────────────────────────┴─────────────────────────────────────────┘
                                            │
                                            ▼ (Watches Git & Auto-Syncs)
                             ArgoCD ApplicationSet (CD ONLY)
                                            │
        ┌───────────────────────────────────┴───────────────────────────────────┐
        ▼                                                                       ▼
Method 1: Local Mac mini (OrbStack + KinD CKA)            Method 2: AWS Cloud (Terraform IaC)
  ├── Terraform (kubernetes provider: 6 namespaces)         ├── Terraform (Helm: argo-cd 7.6.8 on EKS)
  ├── ArgoCD auto-syncs cap06-dev ... cap06-prod            ├── AWS ALB Ingress (Public Subnets)
  └── Node.js 20 Express non-root app (:3000)               └── HPA + PDB on perf/pre-prod/prod


cap06-gitops-jenkins-argocd-app/
├── terraform/
│   ├── method1-local-kind/
│   │   ├── versions.tf
│   │   ├── main.tf
│   │   └── outputs.tf
│   └── method2-aws-eks/
│       ├── versions.tf
│       ├── variables.tf
│       ├── argocd.tf
│       └── outputs.tf
├── app/
│   ├── package.json
│   ├── server.js
│   └── Dockerfile
├── k8s/
│   ├── base/
│   │   ├── kustomization.yaml
│   │   ├── deployment.yaml
│   │   └── service.yaml
│   └── overlays/
│       ├── dev/kustomization.yaml
│       ├── qa/kustomization.yaml
│       ├── perf/
│       │   ├── kustomization.yaml
│       │   └── hpa.yaml
│       ├── uat/kustomization.yaml
│       ├── pre-prod/
│       │   ├── kustomization.yaml
│       │   └── pdb.yaml
│       └── prod/
│           ├── kustomization.yaml
│           ├── hpa.yaml
│           ├── pdb.yaml
│           └── ingress-alb.yaml
├── argocd/
│   └── applicationset.yaml
├── scripts/
│   ├── build-and-load.sh
│   ├── promote.sh
│   ├── validate.sh
│   └── autofix.sh
├── docs/
│   ├── local_instructions_execution_validation.txt
│   ├── aws_terraform_execution_validation.txt
│   ├── jenkins_gitops_instructions_execution_validation.txt
│   └── argocd_sync_troubleshooting.txt
├── sonar-project.properties
├── .env.example
├── .gitignore
├── .gitignore.example
├── Jenkinsfile
└── README.md


# cap06-gitops-jenkins-argocd-app

Production-grade **Hybrid GitOps Platform (`GitHub → Jenkins CI → ArgoCD CD → Kubernetes`)** where **Jenkins handles CI only** (unit tests, SonarQube Quality Gate, multi-stage Docker build, Trivy scan, Docker Hub push, and `[skip ci]` GitOps tag bump) and **ArgoCD handles CD declaratively** across **6 environments (`dev` → `prod`)**, provisioned with **Terraform** across **Method 1 (Local KinD `cka`)** and **Method 2 (AWS EKS Helm `argo-cd`)**.

## Quick Start (Method 1: Local KinD + ArgoCD)
```bash
cp .env.example .env
chmod +x scripts/*.sh
./scripts/autofix.sh
./scripts/validate.sh
cd terraform/method1-local-kind && terraform init && terraform apply -auto-approve && cd ../..
./scripts/build-and-load.sh v1.0.0
kubectl apply -f argocd/applicationset.yaml
kubectl get applications -n argocd | grep cap06
