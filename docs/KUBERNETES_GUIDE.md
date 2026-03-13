# Kubernetes Deployment Guide

This guide covers deploying the full-stack application to Kubernetes clusters.

## Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│    Frontend     │    │     Backend     │    │   PostgreSQL    │
│   (React/Nginx) │    │  (Node.js/API)  │    │   (Database)    │
│                 │    │                 │    │                 │
│ Port: 80        │    │ Port: 5000      │    │ Port: 5432      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                    ┌─────────────────┐
                    │     Ingress     │
                    │ (Load Balancer) │
                    │                 │
                    │ Port: 80/443    │
                    └─────────────────┘
```

## Prerequisites

### Local Development
- **minikube** or **kind** for local Kubernetes
- **kubectl** CLI tool
- **Docker** for building images

### Cloud Deployment
- **AWS EKS**, **Azure AKS**, or **Google GKE** cluster
- **kubectl** configured for your cluster
- **Helm** (optional but recommended)

## Deployment Steps

### 1. Prepare Docker Images

```bash
# Build and tag images
docker build -t your-username/devops-frontend:v1.0.0 ./frontend
docker build -t your-username/devops-backend:v1.0.0 ./backend

# Push to registry
docker push your-username/devops-frontend:v1.0.0
docker push your-username/devops-backend:v1.0.0
```

### 2. Update Kubernetes Manifests

Update image references in deployment files:

```yaml
# k8s/frontend-deployment.yaml
spec:
  template:
    spec:
      containers:
      - name: frontend
        image: your-username/devops-frontend:v1.0.0

# k8s/backend-deployment.yaml
spec:
  template:
    spec:
      containers:
      - name: backend
        image: your-username/devops-backend:v1.0.0
```

### 3. Deploy to Kubernetes

```bash
# Create namespace
kubectl apply -f k8s/namespace.yaml

# Deploy secrets and config
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/configmap.yaml

# Deploy database
kubectl apply -f k8s/postgres-pv.yaml
kubectl apply -f k8s/postgres-deployment.yaml

# Wait for database to be ready
kubectl wait --for=condition=ready pod -l app=postgres -n devops-app --timeout=300s

# Deploy application
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/frontend-deployment.yaml

# Deploy ingress
kubectl apply -f k8s/ingress.yaml
```

### 4. Verify Deployment

```bash
# Check all resources
kubectl get all -n devops-app

# Check pod status
kubectl get pods -n devops-app

# View logs
kubectl logs -f deployment/backend-deployment -n devops-app
kubectl logs -f deployment/frontend-deployment -n devops-app
```

## Configuration Management

### Secrets Management

```bash
# Create secrets manually
kubectl create secret generic app-secrets \
  --from-literal=postgres-password=your-password \
  --from-literal=jwt-secret=your-jwt-secret \
  -n devops-app

# Or use the provided secrets.yaml
kubectl apply -f k8s/secrets.yaml
```

### ConfigMaps

```bash
# Update configuration
kubectl edit configmap app-config -n devops-app

# Restart deployments to pick up changes
kubectl rollout restart deployment/backend-deployment -n devops-app
kubectl rollout restart deployment/frontend-deployment -n devops-app
```

## Scaling and Updates

### Horizontal Scaling

```bash
# Scale backend
kubectl scale deployment backend-deployment --replicas=3 -n devops-app

# Scale frontend
kubectl scale deployment frontend-deployment --replicas=2 -n devops-app

# Auto-scaling (HPA)
kubectl autoscale deployment backend-deployment \
  --cpu-percent=70 \
  --min=2 \
  --max=10 \
  -n devops-app
```

### Rolling Updates

```bash
# Update image
kubectl set image deployment/backend-deployment \
  backend=your-username/devops-backend:v1.1.0 \
  -n devops-app

# Check rollout status
kubectl rollout status deployment/backend-deployment -n devops-app

# Rollback if needed
kubectl rollout undo deployment/backend-deployment -n devops-app
```

## Networking

### Services

```yaml
# ClusterIP (internal)
apiVersion: v1
kind: Service
metadata:
  name: backend-service
spec:
  type: ClusterIP
  ports:
  - port: 5000
    targetPort: 5000

# LoadBalancer (external)
apiVersion: v1
kind: Service
metadata:
  name: frontend-service
spec:
  type: LoadBalancer
  ports:
  - port: 80
    targetPort: 80
```

### Ingress Configuration

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: app-ingress
  annotations:
    kubernetes.io/ingress.class: nginx
    cert-manager.io/cluster-issuer: letsencrypt-prod
spec:
  tls:
  - hosts:
    - your-domain.com
    secretName: app-tls
  rules:
  - host: your-domain.com
    http:
      paths:
      - path: /api
        pathType: Prefix
        backend:
          service:
            name: backend-service
            port:
              number: 5000
      - path: /
        pathType: Prefix
        backend:
          service:
            name: frontend-service
            port:
              number: 80
```

## Storage

### Persistent Volumes

```yaml
# Local storage
apiVersion: v1
kind: PersistentVolume
metadata:
  name: postgres-pv
spec:
  capacity:
    storage: 10Gi
  accessModes:
    - ReadWriteOnce
  hostPath:
    path: /data/postgres

# Cloud storage (AWS EBS)
apiVersion: v1
kind: PersistentVolume
metadata:
  name: postgres-pv
spec:
  capacity:
    storage: 10Gi
  accessModes:
    - ReadWriteOnce
  awsElasticBlockStore:
    volumeID: vol-1234567890abcdef0
    fsType: ext4
```

## Monitoring in Kubernetes

### Deploy Monitoring Stack

```bash
# Deploy Prometheus
kubectl apply -f k8s/monitoring/prometheus-deployment.yaml

# Deploy Grafana
kubectl apply -f k8s/monitoring/grafana-deployment.yaml

# Access via port-forward
kubectl port-forward service/prometheus-service 9090:9090 -n devops-app
kubectl port-forward service/grafana-service 3000:3000 -n devops-app
```

### Service Monitoring

```yaml
# ServiceMonitor for Prometheus
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: backend-monitor
spec:
  selector:
    matchLabels:
      app: backend
  endpoints:
  - port: http
    path: /metrics
```

## Troubleshooting

### Common Issues

1. **ImagePullBackOff**
```bash
# Check image name and registry access
kubectl describe pod <pod-name> -n devops-app

# Update image pull secrets if needed
kubectl create secret docker-registry regcred \
  --docker-server=docker.io \
  --docker-username=your-username \
  --docker-password=your-password \
  -n devops-app
```

2. **CrashLoopBackOff**
```bash
# Check application logs
kubectl logs <pod-name> -n devops-app

# Check resource limits
kubectl describe pod <pod-name> -n devops-app
```

3. **Service Connection Issues**
```bash
# Test service connectivity
kubectl run test-pod --image=busybox -it --rm -- /bin/sh
# Inside pod: wget -qO- http://backend-service:5000/health

# Check service endpoints
kubectl get endpoints -n devops-app
```

### Debugging Commands

```bash
# Get all resources
kubectl get all -n devops-app

# Describe resources
kubectl describe deployment backend-deployment -n devops-app
kubectl describe service backend-service -n devops-app
kubectl describe ingress app-ingress -n devops-app

# Check events
kubectl get events -n devops-app --sort-by='.lastTimestamp'

# Execute into pod
kubectl exec -it <pod-name> -n devops-app -- /bin/sh

# Port forward for testing
kubectl port-forward service/backend-service 5000:5000 -n devops-app
```

## Security Best Practices

### RBAC (Role-Based Access Control)

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: app-role
  namespace: devops-app
rules:
- apiGroups: [""]
  resources: ["pods", "services"]
  verbs: ["get", "list", "watch"]

---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: app-rolebinding
  namespace: devops-app
subjects:
- kind: ServiceAccount
  name: app-serviceaccount
  namespace: devops-app
roleRef:
  kind: Role
  name: app-role
  apiGroup: rbac.authorization.k8s.io
```

### Network Policies

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: backend-netpol
  namespace: devops-app
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: frontend
    ports:
    - protocol: TCP
      port: 5000
```

### Pod Security

```yaml
apiVersion: v1
kind: Pod
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 1000
    fsGroup: 2000
  containers:
  - name: backend
    securityContext:
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true
      capabilities:
        drop:
        - ALL
```

## Performance Optimization

### Resource Management

```yaml
resources:
  requests:
    memory: "256Mi"
    cpu: "250m"
  limits:
    memory: "512Mi"
    cpu: "500m"
```

### Horizontal Pod Autoscaler

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: backend-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: backend-deployment
  minReplicas: 2
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```