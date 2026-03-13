# Complete Setup Guide

This guide will walk you through setting up the entire full-stack DevOps application from development to production.

## Prerequisites

### Required Tools
- **Docker & Docker Compose**: Container runtime
- **Node.js 18+**: For local development
- **Git**: Version control
- **kubectl**: Kubernetes CLI
- **Terraform**: Infrastructure as Code (for cloud deployment)

### Optional Tools
- **Helm**: Kubernetes package manager
- **AWS CLI**: For AWS deployment
- **Azure CLI**: For Azure deployment

## Local Development Setup

### 1. Clone and Setup Environment

```bash
git clone <your-repo-url>
cd devops-fullstack-app

# Copy environment files
cp backend/.env.example backend/.env
cp frontend/.env.example frontend/.env

# Update environment variables as needed
```

### 2. Start with Docker Compose

```bash
# Start all services
docker-compose up -d

# Check service status
docker-compose ps

# View logs
docker-compose logs -f
```

### 3. Access Applications

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000
- **Database**: localhost:5432
- **Redis**: localhost:6379

### 4. Development Workflow

```bash
# Frontend development
cd frontend
npm install
npm start

# Backend development
cd backend
npm install
npm run dev

# Run tests
npm test
```

## Production Deployment

### Docker Deployment

1. **Build Production Images**
```bash
# Build frontend
docker build -t your-username/devops-frontend:latest ./frontend

# Build backend
docker build -t your-username/devops-backend:latest ./backend

# Push to registry
docker push your-username/devops-frontend:latest
docker push your-username/devops-backend:latest
```

### Kubernetes Deployment

1. **Local Kubernetes (minikube/kind)**
```bash
# Start minikube
minikube start

# Deploy application
kubectl apply -f k8s/

# Access via port-forward
kubectl port-forward service/frontend-service 3000:80 -n devops-app
```

2. **Cloud Kubernetes**
```bash
# AWS EKS
./deploy/scripts/deploy-aws.sh

# Update kubeconfig
aws eks update-kubeconfig --region us-west-2 --name devops-app-cluster

# Deploy application
kubectl apply -f k8s/
```

## Monitoring Setup

### 1. Start Monitoring Stack

```bash
# Local monitoring with Docker Compose
docker-compose -f monitoring/docker-compose.monitoring.yml up -d

# Kubernetes monitoring
kubectl apply -f k8s/monitoring/
```

### 2. Access Monitoring Tools

- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3001 (admin/admin)
- **AlertManager**: http://localhost:9093

### 3. Configure Dashboards

1. Login to Grafana
2. Import dashboards from `monitoring/grafana/dashboards/`
3. Configure data sources and alerts

## CI/CD Pipeline

### GitHub Actions Setup

1. **Add Repository Secrets**
```
DOCKER_USERNAME: your-dockerhub-username
DOCKER_PASSWORD: your-dockerhub-password
KUBE_CONFIG: base64-encoded-kubeconfig
```

2. **Pipeline Triggers**
- Push to `main`: Full deployment
- Pull requests: Tests only
- Manual triggers: Available

### Pipeline Stages

1. **Test Stage**
   - Lint code
   - Run unit tests
   - Security scanning

2. **Build Stage**
   - Build Docker images
   - Push to registry
   - Tag with commit SHA

3. **Deploy Stage**
   - Update Kubernetes manifests
   - Deploy to cluster
   - Run health checks

## Troubleshooting

### Common Issues

1. **Database Connection Issues**
```bash
# Check PostgreSQL status
docker-compose logs postgres

# Test connection
docker-compose exec backend npm run migrate
```

2. **Frontend Build Issues**
```bash
# Clear cache and rebuild
cd frontend
rm -rf node_modules package-lock.json
npm install
npm run build
```

3. **Kubernetes Deployment Issues**
```bash
# Check pod status
kubectl get pods -n devops-app

# View pod logs
kubectl logs -f deployment/backend-deployment -n devops-app

# Describe resources
kubectl describe deployment backend-deployment -n devops-app
```

### Health Checks

```bash
# Application health
curl http://localhost:5000/health

# Database health
docker-compose exec postgres pg_isready -U postgres

# Kubernetes health
kubectl get pods -n devops-app
```

## Security Considerations

### Environment Variables
- Never commit `.env` files
- Use Kubernetes secrets for sensitive data
- Rotate JWT secrets regularly

### Network Security
- Use HTTPS in production
- Configure proper CORS settings
- Implement rate limiting

### Container Security
- Use non-root users in containers
- Scan images for vulnerabilities
- Keep base images updated

## Performance Optimization

### Database
- Configure connection pooling
- Add database indexes
- Monitor query performance

### Frontend
- Enable gzip compression
- Use CDN for static assets
- Implement caching strategies

### Backend
- Use Redis for caching
- Implement API rate limiting
- Monitor response times

## Backup and Recovery

### Database Backups
```bash
# Create backup
docker-compose exec postgres pg_dump -U postgres devops_app > backup.sql

# Restore backup
docker-compose exec -T postgres psql -U postgres devops_app < backup.sql
```

### Kubernetes Backups
```bash
# Backup cluster state
kubectl get all -n devops-app -o yaml > cluster-backup.yaml

# Backup persistent volumes
kubectl get pv,pvc -n devops-app -o yaml > storage-backup.yaml
```