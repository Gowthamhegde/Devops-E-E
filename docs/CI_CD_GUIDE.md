# CI/CD Pipeline Guide

This guide explains the complete CI/CD pipeline setup using GitHub Actions for automated testing, building, and deployment.

## Pipeline Overview

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Code      │    │    Test     │    │    Build    │    │   Deploy    │
│   Push      │───▶│   & Lint    │───▶│   Images    │───▶│ to K8s      │
│             │    │             │    │             │    │             │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
```

## Pipeline Stages

### 1. Trigger Events
- **Push to main**: Full pipeline (test → build → deploy)
- **Pull Request**: Test and build only
- **Manual trigger**: Available for all branches

### 2. Test Stage
- **Linting**: ESLint for code quality
- **Unit Tests**: Jest for backend, React Testing Library for frontend
- **Security Scanning**: Dependency vulnerability checks
- **Code Coverage**: Generate coverage reports

### 3. Build Stage
- **Docker Images**: Multi-stage builds for optimization
- **Image Scanning**: Security vulnerability scanning
- **Registry Push**: Push to Docker Hub with tags
- **Artifact Storage**: Store build artifacts

### 4. Deploy Stage
- **Kubernetes Deployment**: Update cluster with new images
- **Health Checks**: Verify deployment success
- **Rollback**: Automatic rollback on failure

## GitHub Actions Setup

### 1. Repository Secrets

Add these secrets to your GitHub repository:

```
Settings → Secrets and variables → Actions → New repository secret
```

**Required Secrets:**
```
DOCKER_USERNAME          # Docker Hub username
DOCKER_PASSWORD          # Docker Hub password or access token
KUBE_CONFIG             # Base64 encoded kubeconfig file
```

**Optional Secrets:**
```
SLACK_WEBHOOK_URL       # For Slack notifications
SONAR_TOKEN            # For SonarQube code analysis
AWS_ACCESS_KEY_ID      # For AWS deployment
AWS_SECRET_ACCESS_KEY  # For AWS deployment
```

### 2. Workflow Configuration

The main workflow file is `.github/workflows/ci-cd.yml`:

```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]
  workflow_dispatch:  # Manual trigger

env:
  DOCKER_REGISTRY: docker.io
  DOCKER_USERNAME: ${{ secrets.DOCKER_USERNAME }}
```

### 3. Job Dependencies

```yaml
jobs:
  frontend-test:
    # Frontend testing job
  
  backend-test:
    # Backend testing job
  
  build-and-push:
    needs: [frontend-test, backend-test]
    if: github.ref == 'refs/heads/main'
    # Build and push Docker images
  
  deploy:
    needs: build-and-push
    if: github.ref == 'refs/heads/main'
    # Deploy to Kubernetes
```

## Detailed Pipeline Steps

### Frontend Testing

```yaml
frontend-test:
  runs-on: ubuntu-latest
  defaults:
    run:
      working-directory: ./frontend
  
  steps:
  - uses: actions/checkout@v3
  
  - name: Setup Node.js
    uses: actions/setup-node@v3
    with:
      node-version: '18'
      cache: 'npm'
      cache-dependency-path: frontend/package-lock.json
  
  - name: Install dependencies
    run: npm ci
  
  - name: Run linting
    run: npm run lint
  
  - name: Run tests
    run: npm test -- --coverage --watchAll=false
  
  - name: Upload coverage
    uses: codecov/codecov-action@v3
    with:
      directory: ./frontend/coverage
```

### Backend Testing

```yaml
backend-test:
  runs-on: ubuntu-latest
  defaults:
    run:
      working-directory: ./backend
  
  services:
    postgres:
      image: postgres:15
      env:
        POSTGRES_PASSWORD: password
        POSTGRES_DB: test_db
      options: >-
        --health-cmd pg_isready
        --health-interval 10s
        --health-timeout 5s
        --health-retries 5
      ports:
        - 5432:5432
  
  steps:
  - uses: actions/checkout@v3
  
  - name: Setup Node.js
    uses: actions/setup-node@v3
    with:
      node-version: '18'
      cache: 'npm'
      cache-dependency-path: backend/package-lock.json
  
  - name: Install dependencies
    run: npm ci
  
  - name: Run linting
    run: npm run lint
  
  - name: Run tests
    run: npm test -- --coverage
    env:
      NODE_ENV: test
      DB_HOST: localhost
      DB_PORT: 5432
      DB_NAME: test_db
      DB_USER: postgres
      DB_PASSWORD: password
      JWT_SECRET: test-secret
```

### Docker Build and Push

```yaml
build-and-push:
  needs: [frontend-test, backend-test]
  runs-on: ubuntu-latest
  if: github.ref == 'refs/heads/main'
  
  steps:
  - uses: actions/checkout@v3
  
  - name: Set up Docker Buildx
    uses: docker/setup-buildx-action@v2
  
  - name: Login to Docker Hub
    uses: docker/login-action@v2
    with:
      username: ${{ env.DOCKER_USERNAME }}
      password: ${{ secrets.DOCKER_PASSWORD }}
  
  - name: Build and push Frontend
    uses: docker/build-push-action@v4
    with:
      context: ./frontend
      push: true
      tags: |
        ${{ env.DOCKER_USERNAME }}/devops-frontend:latest
        ${{ env.DOCKER_USERNAME }}/devops-frontend:${{ github.sha }}
      cache-from: type=gha
      cache-to: type=gha,mode=max
  
  - name: Build and push Backend
    uses: docker/build-push-action@v4
    with:
      context: ./backend
      push: true
      tags: |
        ${{ env.DOCKER_USERNAME }}/devops-backend:latest
        ${{ env.DOCKER_USERNAME }}/devops-backend:${{ github.sha }}
      cache-from: type=gha
      cache-to: type=gha,mode=max
```

### Kubernetes Deployment

```yaml
deploy:
  needs: build-and-push
  runs-on: ubuntu-latest
  if: github.ref == 'refs/heads/main'
  
  steps:
  - uses: actions/checkout@v3
  
  - name: Configure kubectl
    uses: azure/k8s-set-context@v1
    with:
      method: kubeconfig
      kubeconfig: ${{ secrets.KUBE_CONFIG }}
  
  - name: Deploy to Kubernetes
    run: |
      # Update image tags
      sed -i "s|your-dockerhub-username/devops-frontend:latest|${{ env.DOCKER_USERNAME }}/devops-frontend:${{ github.sha }}|g" k8s/frontend-deployment.yaml
      sed -i "s|your-dockerhub-username/devops-backend:latest|${{ env.DOCKER_USERNAME }}/devops-backend:${{ github.sha }}|g" k8s/backend-deployment.yaml
      
      # Apply manifests
      kubectl apply -f k8s/
      
      # Wait for rollout
      kubectl rollout status deployment/backend-deployment -n devops-app
      kubectl rollout status deployment/frontend-deployment -n devops-app
  
  - name: Verify deployment
    run: |
      kubectl get pods -n devops-app
      kubectl get services -n devops-app
```

## Advanced Pipeline Features

### 1. Multi-Environment Deployment

```yaml
deploy-staging:
  needs: build-and-push
  runs-on: ubuntu-latest
  if: github.ref == 'refs/heads/develop'
  environment: staging
  
  steps:
  - name: Deploy to Staging
    run: |
      kubectl config use-context staging-cluster
      kubectl apply -f k8s/ -n staging

deploy-production:
  needs: build-and-push
  runs-on: ubuntu-latest
  if: github.ref == 'refs/heads/main'
  environment: production
  
  steps:
  - name: Deploy to Production
    run: |
      kubectl config use-context production-cluster
      kubectl apply -f k8s/ -n production
```

### 2. Security Scanning

```yaml
security-scan:
  runs-on: ubuntu-latest
  steps:
  - uses: actions/checkout@v3
  
  - name: Run Trivy vulnerability scanner
    uses: aquasecurity/trivy-action@master
    with:
      image-ref: '${{ env.DOCKER_USERNAME }}/devops-backend:${{ github.sha }}'
      format: 'sarif'
      output: 'trivy-results.sarif'
  
  - name: Upload Trivy scan results
    uses: github/codeql-action/upload-sarif@v2
    with:
      sarif_file: 'trivy-results.sarif'
```

### 3. Notifications

```yaml
notify:
  runs-on: ubuntu-latest
  needs: [deploy]
  if: always()
  
  steps:
  - name: Slack Notification
    uses: 8398a7/action-slack@v3
    with:
      status: ${{ job.status }}
      channel: '#deployments'
      webhook_url: ${{ secrets.SLACK_WEBHOOK_URL }}
```

## Branch Protection Rules

Configure branch protection in GitHub:

```
Settings → Branches → Add rule
```

**Protection Rules:**
- Require pull request reviews
- Require status checks to pass
- Require branches to be up to date
- Include administrators
- Restrict pushes

**Required Status Checks:**
- `frontend-test`
- `backend-test`
- `security-scan`

## Environment Management

### 1. GitHub Environments

Create environments in GitHub:
- **staging**: Auto-deploy from `develop` branch
- **production**: Manual approval required

### 2. Environment Variables

```yaml
environment: production
env:
  DATABASE_URL: ${{ secrets.PROD_DATABASE_URL }}
  JWT_SECRET: ${{ secrets.PROD_JWT_SECRET }}
  API_URL: https://api.yourapp.com
```

### 3. Deployment Strategies

**Blue-Green Deployment:**
```yaml
- name: Blue-Green Deploy
  run: |
    # Deploy to green environment
    kubectl apply -f k8s/ -l version=green
    
    # Health check
    kubectl wait --for=condition=ready pod -l version=green
    
    # Switch traffic
    kubectl patch service frontend-service -p '{"spec":{"selector":{"version":"green"}}}'
    
    # Cleanup blue environment
    kubectl delete deployment -l version=blue
```

**Canary Deployment:**
```yaml
- name: Canary Deploy
  run: |
    # Deploy canary version (10% traffic)
    kubectl apply -f k8s/canary/
    
    # Monitor metrics
    sleep 300
    
    # Full rollout if healthy
    kubectl apply -f k8s/
```

## Monitoring and Observability

### 1. Pipeline Metrics

```yaml
- name: Collect Metrics
  run: |
    echo "build_duration_seconds $(date +%s)" >> metrics.txt
    echo "test_coverage_percent $COVERAGE" >> metrics.txt
```

### 2. Deployment Tracking

```yaml
- name: Track Deployment
  run: |
    curl -X POST https://api.yourapp.com/deployments \
      -H "Authorization: Bearer ${{ secrets.API_TOKEN }}" \
      -d '{
        "version": "${{ github.sha }}",
        "environment": "production",
        "status": "deployed"
      }'
```

## Troubleshooting

### Common Issues

1. **Test Failures**
```bash
# Check test logs in GitHub Actions
# Fix failing tests locally
npm test -- --verbose

# Update snapshots if needed
npm test -- --updateSnapshot
```

2. **Docker Build Failures**
```bash
# Test build locally
docker build -t test-image ./frontend

# Check Dockerfile syntax
docker build --no-cache -t test-image ./frontend
```

3. **Deployment Failures**
```bash
# Check Kubernetes resources
kubectl get pods -n devops-app
kubectl describe deployment backend-deployment -n devops-app

# Check rollout status
kubectl rollout status deployment/backend-deployment -n devops-app
```

### Debugging Pipeline

```yaml
- name: Debug Information
  run: |
    echo "GitHub SHA: ${{ github.sha }}"
    echo "Branch: ${{ github.ref }}"
    echo "Event: ${{ github.event_name }}"
    kubectl version --client
    docker version
```

## Best Practices

### 1. Security
- Use secrets for sensitive data
- Scan images for vulnerabilities
- Implement least privilege access
- Rotate credentials regularly

### 2. Performance
- Use build caches
- Parallel job execution
- Optimize Docker layers
- Use appropriate runner sizes

### 3. Reliability
- Implement proper error handling
- Use health checks
- Set appropriate timeouts
- Plan for rollback scenarios

### 4. Maintainability
- Keep workflows DRY
- Use reusable actions
- Document pipeline changes
- Version control everything