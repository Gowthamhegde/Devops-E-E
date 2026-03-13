# DevOps Full-Stack Application Makefile

.PHONY: help install build test clean dev prod deploy

# Default target
help:
	@echo "Available commands:"
	@echo "  install     - Install all dependencies"
	@echo "  build       - Build all services"
	@echo "  test        - Run all tests"
	@echo "  lint        - Run linting"
	@echo "  dev         - Start development environment"
	@echo "  prod        - Start production environment"
	@echo "  clean       - Clean up containers and volumes"
	@echo "  deploy      - Deploy to Kubernetes"
	@echo "  monitoring  - Start monitoring stack"

# Install dependencies
install:
	@echo "Installing frontend dependencies..."
	cd frontend && npm install
	@echo "Installing backend dependencies..."
	cd backend && npm install

# Build applications
build:
	@echo "Building frontend..."
	cd frontend && npm run build
	@echo "Building backend..."
	cd backend && npm run build

# Run tests
test:
	@echo "Running frontend tests..."
	cd frontend && npm test -- --watchAll=false
	@echo "Running backend tests..."
	cd backend && npm test

# Run linting
lint:
	@echo "Linting frontend..."
	cd frontend && npm run lint
	@echo "Linting backend..."
	cd backend && npm run lint

# Development environment
dev:
	@echo "Starting development environment..."
	docker-compose up -d
	@echo "Services started:"
	@echo "  Frontend: http://localhost:3000"
	@echo "  Backend:  http://localhost:5000"
	@echo "  Database: localhost:5432"

# Production environment
prod:
	@echo "Starting production environment..."
	docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Clean up
clean:
	@echo "Stopping and removing containers..."
	docker-compose down -v
	docker-compose -f monitoring/docker-compose.monitoring.yml down -v
	@echo "Removing unused images..."
	docker image prune -f

# Deploy to Kubernetes
deploy:
	@echo "Deploying to Kubernetes..."
	kubectl apply -f k8s/namespace.yaml
	kubectl apply -f k8s/secrets.yaml
	kubectl apply -f k8s/configmap.yaml
	kubectl apply -f k8s/postgres-pv.yaml
	kubectl apply -f k8s/postgres-deployment.yaml
	kubectl apply -f k8s/backend-deployment.yaml
	kubectl apply -f k8s/frontend-deployment.yaml
	kubectl apply -f k8s/ingress.yaml
	@echo "Waiting for deployments to be ready..."
	kubectl rollout status deployment/backend-deployment -n devops-app
	kubectl rollout status deployment/frontend-deployment -n devops-app

# Start monitoring
monitoring:
	@echo "Starting monitoring stack..."
	docker-compose -f monitoring/docker-compose.monitoring.yml up -d
	@echo "Monitoring services started:"
	@echo "  Prometheus: http://localhost:9090"
	@echo "  Grafana:    http://localhost:3001 (admin/admin)"
	@echo "  AlertManager: http://localhost:9093"

# Build Docker images
docker-build:
	@echo "Building Docker images..."
	docker build -t devops-frontend:latest ./frontend
	docker build -t devops-backend:latest ./backend

# Push Docker images
docker-push:
	@echo "Pushing Docker images..."
	docker tag devops-frontend:latest $(DOCKER_USERNAME)/devops-frontend:latest
	docker tag devops-backend:latest $(DOCKER_USERNAME)/devops-backend:latest
	docker push $(DOCKER_USERNAME)/devops-frontend:latest
	docker push $(DOCKER_USERNAME)/devops-backend:latest

# Database operations
db-migrate:
	@echo "Running database migrations..."
	docker-compose exec backend npm run migrate

db-seed:
	@echo "Seeding database..."
	docker-compose exec backend npm run seed

# Logs
logs:
	docker-compose logs -f

logs-backend:
	docker-compose logs -f backend

logs-frontend:
	docker-compose logs -f frontend

# Health checks
health:
	@echo "Checking service health..."
	@curl -f http://localhost:5000/health || echo "Backend unhealthy"
	@curl -f http://localhost:3000/health || echo "Frontend unhealthy"