# Full-Stack DevOps Project

A comprehensive full-stack application demonstrating modern DevOps practices with React frontend, Node.js backend, PostgreSQL database, and complete CI/CD pipeline with monitoring.

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│    Frontend     │    │     Backend     │    │   PostgreSQL    │
│   (React/Nginx) │◄──►│  (Node.js/API)  │◄──►│   (Database)    │
│                 │    │                 │    │                 │
│ • Authentication│    │ • JWT Auth      │    │ • User Data     │
│ • Dashboard     │    │ • CRUD APIs     │    │ • Persistence   │
│ • Responsive UI │    │ • Validation    │    │ • Migrations    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                    ┌─────────────────┐
                    │   Monitoring    │
                    │ Prometheus +    │
                    │   Grafana       │
                    └─────────────────┘
```

## 📁 Project Structure

```
├── frontend/                 # React application with Nginx
│   ├── src/                  # React source code
│   ├── public/               # Static assets
│   ├── Dockerfile            # Multi-stage build
│   └── nginx.conf            # Production web server config
├── backend/                  # Node.js Express API
│   ├── models/               # Sequelize models
│   ├── routes/               # API routes
│   ├── middleware/           # Authentication middleware
│   └── Dockerfile            # Backend container
├── database/                 # Database setup
│   └── init.sql              # Initial database schema
├── k8s/                      # Kubernetes manifests
│   ├── deployments/          # Application deployments
│   ├── services/             # Service definitions
│   ├── ingress.yaml          # Load balancer config
│   └── monitoring/           # Monitoring stack
├── monitoring/               # Observability stack
│   ├── prometheus/           # Metrics collection
│   ├── grafana/              # Dashboards and visualization
│   └── docker-compose.monitoring.yml
├── deploy/                   # Deployment scripts
│   ├── aws/terraform/        # AWS infrastructure as code
│   └── scripts/              # Deployment automation
├── .github/workflows/        # CI/CD pipeline
│   └── ci-cd.yml             # GitHub Actions workflow
├── docs/                     # Comprehensive documentation
├── docker-compose.yml        # Local development environment
└── Makefile                  # Development automation
```

## 🚀 Quick Start

### Prerequisites
- Docker & Docker Compose
- Node.js 18+ (for local development)
- kubectl (for Kubernetes deployment)

### 1. Local Development
```bash
# Clone repository
git clone <your-repo-url>
cd devops-fullstack-app

# Start all services
make dev
# or
docker-compose up -d

# Check service status
docker-compose ps
```

### 2. Access Applications
- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000/api
- **Database**: localhost:5432
- **API Health**: http://localhost:5000/health

### 3. Test the Application
```bash
# Create a new account at http://localhost:3000/signup
# Login and access the dashboard
# API endpoints are available at http://localhost:5000/api
```

## 🛠️ Development Workflow

### Frontend Development
```bash
cd frontend
npm install
npm start          # Development server
npm test           # Run tests
npm run lint       # Code linting
npm run build      # Production build
```

### Backend Development
```bash
cd backend
npm install
npm run dev        # Development with nodemon
npm test           # Run tests
npm run lint       # Code linting
npm run migrate    # Database migrations
```

### Using Makefile
```bash
make help          # Show all available commands
make install       # Install all dependencies
make test          # Run all tests
make build         # Build all services
make clean         # Clean up containers
```

## 🐳 Docker & Containers

### Multi-stage Builds
- **Frontend**: React build → Nginx production server
- **Backend**: Node.js with security hardening
- **Health Checks**: Built-in container health monitoring

### Container Features
- Non-root user execution
- Minimal attack surface
- Optimized layer caching
- Security scanning ready

## ☸️ Kubernetes Deployment

### Local Kubernetes
```bash
# Using minikube or kind
make deploy
# or
kubectl apply -f k8s/
```

### Cloud Deployment (AWS EKS)
```bash
# Deploy infrastructure
cd deploy/aws/terraform
terraform init && terraform apply

# Deploy application
./deploy/scripts/deploy-aws.sh
```

### Kubernetes Features
- **Deployments**: Rolling updates and rollbacks
- **Services**: Load balancing and service discovery
- **Ingress**: SSL termination and routing
- **Secrets**: Secure credential management
- **ConfigMaps**: Environment configuration
- **Persistent Volumes**: Database storage
- **Health Checks**: Liveness and readiness probes

## 🔄 CI/CD Pipeline

### GitHub Actions Workflow
```yaml
Trigger: Push to main/develop, Pull Requests
├── Frontend Tests (ESLint, Jest, Build)
├── Backend Tests (ESLint, Jest, Integration)
├── Security Scanning (Dependencies, Images)
├── Docker Build & Push (Multi-arch support)
└── Kubernetes Deployment (Rolling update)
```

### Pipeline Features
- **Parallel Testing**: Frontend and backend tests run simultaneously
- **Security Scanning**: Vulnerability detection in dependencies and images
- **Multi-environment**: Staging and production deployments
- **Rollback**: Automatic rollback on deployment failure
- **Notifications**: Slack/email notifications on pipeline events

### Required Secrets
```bash
DOCKER_USERNAME          # Docker Hub credentials
DOCKER_PASSWORD
KUBE_CONFIG             # Base64 encoded kubeconfig
SLACK_WEBHOOK_URL       # Optional: Slack notifications
```

## 📊 Monitoring & Observability

### Monitoring Stack
```bash
# Start monitoring services
make monitoring
# or
docker-compose -f monitoring/docker-compose.monitoring.yml up -d
```

### Access Monitoring Tools
- **Prometheus**: http://localhost:9090 (Metrics collection)
- **Grafana**: http://localhost:3001 (Dashboards) - admin/admin
- **AlertManager**: http://localhost:9093 (Alert management)

### Metrics & Alerts
- **Application Metrics**: Response times, error rates, throughput
- **Infrastructure Metrics**: CPU, memory, disk usage
- **Custom Alerts**: High error rates, service downtime
- **Dashboards**: Pre-configured Grafana dashboards

## 🌐 Cloud Deployment Options

### AWS (EKS)
- **Infrastructure**: Terraform for VPC, EKS cluster, node groups
- **Load Balancer**: Application Load Balancer with SSL
- **Storage**: EBS volumes for persistent data
- **Monitoring**: CloudWatch integration

### Azure (AKS)
- **Resource Groups**: Organized resource management
- **Azure Load Balancer**: Traffic distribution
- **Azure Disk**: Persistent storage
- **Azure Monitor**: Integrated monitoring

### DigitalOcean (DOKS)
- **Managed Kubernetes**: Simplified cluster management
- **Load Balancer**: DigitalOcean Load Balancer
- **Block Storage**: Persistent volumes
- **Monitoring**: Built-in cluster monitoring

## 🔒 Security Features

### Application Security
- **JWT Authentication**: Secure token-based auth
- **Password Hashing**: bcrypt with salt
- **Input Validation**: Express-validator middleware
- **Rate Limiting**: API request throttling
- **CORS Configuration**: Cross-origin request control
- **Security Headers**: Helmet.js security headers

### Container Security
- **Non-root Users**: Containers run as non-privileged users
- **Read-only Filesystems**: Immutable container filesystems
- **Security Scanning**: Automated vulnerability scanning
- **Minimal Base Images**: Alpine Linux for smaller attack surface

### Kubernetes Security
- **RBAC**: Role-based access control
- **Network Policies**: Pod-to-pod communication control
- **Secrets Management**: Encrypted credential storage
- **Pod Security**: Security contexts and policies

## 📚 Documentation

### Comprehensive Guides
- **[Setup Guide](./docs/SETUP_GUIDE.md)**: Complete installation and configuration
- **[Kubernetes Guide](./docs/KUBERNETES_GUIDE.md)**: Detailed K8s deployment
- **[CI/CD Guide](./docs/CI_CD_GUIDE.md)**: Pipeline configuration and troubleshooting

### API Documentation
- **Authentication Endpoints**: `/api/auth/signup`, `/api/auth/login`, `/api/auth/profile`
- **Health Check**: `/health` - Application health status
- **OpenAPI Spec**: Available at `/api/docs` (when implemented)

## 🧪 Testing Strategy

### Frontend Testing
- **Unit Tests**: React Testing Library
- **Integration Tests**: API integration
- **E2E Tests**: Cypress (optional)
- **Code Coverage**: Jest coverage reports

### Backend Testing
- **Unit Tests**: Jest with Supertest
- **Integration Tests**: Database integration
- **API Tests**: Endpoint testing
- **Security Tests**: Authentication and authorization

## 🚨 Troubleshooting

### Common Issues
```bash
# Check service health
make health

# View logs
make logs
make logs-backend
make logs-frontend

# Database issues
make db-migrate
docker-compose exec postgres psql -U postgres -d devops_app

# Kubernetes issues
kubectl get pods -n devops-app
kubectl logs -f deployment/backend-deployment -n devops-app
```

### Debug Commands
```bash
# Container debugging
docker-compose exec backend /bin/sh
docker-compose exec frontend /bin/sh

# Kubernetes debugging
kubectl exec -it <pod-name> -n devops-app -- /bin/sh
kubectl describe pod <pod-name> -n devops-app
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

### Development Standards
- Follow ESLint configuration
- Write tests for new features
- Update documentation
- Use conventional commit messages

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **React Team**: Frontend framework
- **Express.js**: Backend framework
- **PostgreSQL**: Database system
- **Docker**: Containerization
- **Kubernetes**: Container orchestration
- **Prometheus & Grafana**: Monitoring stack
- **GitHub Actions**: CI/CD platform

---

**Built with ❤️ for learning DevOps practices**

For detailed setup instructions, see the [Setup Guide](./docs/SETUP_GUIDE.md).