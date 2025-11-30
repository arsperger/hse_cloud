# My Web App - Kubernetes Deployment

A fault-tolerant web application deployment in Managed Kubernetes using Helm.

## Project Structure

```text
repo/
├── manifests/
│   ├── namespace.yaml
│   ├── backend-deployment.yaml
│   ├── backend-service.yaml
│   ├── frontend-configmap.yaml
│   ├── frontend-deployment.yaml
│   ├── frontend-service.yaml
│   └── ingress.yaml
│
├── helm-charts/
│   └── my-web-app/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│           ├── _helpers.tpl
│           ├── backend-deployment.yaml
│           ├── backend-service.yaml
│           ├── frontend-configmap.yaml
│           ├── frontend-deployment.yaml
│           ├── frontend-service.yaml
│           └── ingress.yaml
│
└── README.md
```

## Application Components

- **Frontend**: Nginx web server serving static files
- **Backend**: Echo-server API returning JSON responses
- **Ingress**: NGINX Ingress Controller for traffic routing

## Prerequisites

- Kubernetes cluster (e.g., Yandex Managed Service for Kubernetes)
- kubectl configured to connect to the cluster
- Helm 3.x installed
- NGINX Ingress Controller installed in the cluster

### Installing NGINX Ingress Controller

```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  --create-namespace \
  --set controller.service.type=LoadBalancer
```

## Deployment via kubectl (Part 1)

```bash
# Navigate to manifests directory
cd repo/manifests

# Create namespace and apply all manifests
kubectl apply -f namespace.yaml
kubectl apply -f .

# Check status
kubectl get pods -n production
kubectl get svc,ingress -n production
```

## Deployment via Helm (Part 2)

```bash
# Install the application
helm install my-release ./repo/helm-charts/my-web-app \
  -n production \
  --create-namespace

# Check status
helm status my-release -n production
kubectl get pods -n production

# Upgrade (e.g., change replica count)
helm upgrade my-release ./repo/helm-charts/my-web-app \
  -n production \
  --set backend.replicaCount=3

# Uninstall
helm uninstall my-release -n production
```

## Testing the Application

```bash
# Get LoadBalancer IP
INGRESS_IP=$(kubectl get svc ingress-nginx-controller -n ingress-nginx \
  -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

# Test Frontend
curl http://$INGRESS_IP/

# Test Backend API
curl http://$INGRESS_IP/api
```

## Useful Commands

```bash
# List pods
kubectl get pods -n production

# Describe pod (to verify Probes configuration)
kubectl describe pod <pod-name> -n production

# View logs
kubectl logs -f <pod-name> -n production

# Scale via kubectl
kubectl scale deployment my-release-my-web-app-backend --replicas=3 -n production

# Scale via Helm
helm upgrade my-release ./repo/helm-charts/my-web-app \
  -n production \
  --set backend.replicaCount=3
```
