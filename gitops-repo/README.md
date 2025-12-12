# GitOps Infrastructure Repository

This repository contains infrastructure configuration for GitOps deployment using ArgoCD.

## Structure

```
gitops-repo/
├── apps/                      # App of Apps pattern
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── argocd.yaml        # ArgoCD Application for ArgoCD itself
│       ├── ingress-nginx.yaml # ArgoCD Application for Ingress Controller
│       ├── sealed-secrets.yaml
│       └── my-web-app.yaml
│
├── charts/
│   ├── ingress-nginx/         # Values for ingress-nginx
│   │   └── values.yaml
│   ├── sealed-secrets/        # Values for sealed-secrets
│   │   └── values.yaml
│   └── my-web-app/            # Custom application Helm chart
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│           ├── deployment.yaml
│           ├── service.yaml
│           └── ingress.yaml
│
└── argocd/
    ├── namespace.yaml
    ├── install.yaml           # ArgoCD installation manifests
    └── root-app.yaml          # Root Application (bootstrap)
```

## Quick Start

### 1. Install ArgoCD

```bash
kubectl apply -f argocd/namespace.yaml
kubectl apply -f argocd/install.yaml
```

### 2. Get ArgoCD admin password

```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### 3. Apply Root Application

```bash
kubectl apply -f argocd/root-app.yaml
```

## GitOps Workflow

1. Make changes to this repository
2. Commit and push to GitLab
3. ArgoCD automatically syncs changes to the cluster
