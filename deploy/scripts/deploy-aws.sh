#!/bin/bash

set -e

echo "🚀 Starting AWS EKS deployment..."

# Check prerequisites
command -v terraform >/dev/null 2>&1 || { echo "❌ Terraform is required but not installed. Aborting." >&2; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo "❌ kubectl is required but not installed. Aborting." >&2; exit 1; }
command -v aws >/dev/null 2>&1 || { echo "❌ AWS CLI is required but not installed. Aborting." >&2; exit 1; }

# Set variables
AWS_REGION=${AWS_REGION:-us-west-2}
CLUSTER_NAME=${CLUSTER_NAME:-devops-app-cluster}

echo "📋 Configuration:"
echo "  AWS Region: $AWS_REGION"
echo "  Cluster Name: $CLUSTER_NAME"

# Deploy infrastructure with Terraform
echo "🏗️  Deploying infrastructure with Terraform..."
cd deploy/aws/terraform

terraform init
terraform plan -var="aws_region=$AWS_REGION" -var="cluster_name=$CLUSTER_NAME"
terraform apply -var="aws_region=$AWS_REGION" -var="cluster_name=$CLUSTER_NAME" -auto-approve

# Get cluster info
CLUSTER_ENDPOINT=$(terraform output -raw cluster_endpoint)
echo "✅ EKS cluster created: $CLUSTER_ENDPOINT"

# Configure kubectl
echo "🔧 Configuring kubectl..."
aws eks update-kubeconfig --region $AWS_REGION --name $CLUSTER_NAME

# Install NGINX Ingress Controller
echo "🌐 Installing NGINX Ingress Controller..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.2/deploy/static/provider/aws/deploy.yaml

# Wait for ingress controller to be ready
echo "⏳ Waiting for ingress controller to be ready..."
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=300s

# Install cert-manager for SSL
echo "🔒 Installing cert-manager..."
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.0/cert-manager.yaml

# Wait for cert-manager to be ready
kubectl wait --namespace cert-manager \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/instance=cert-manager \
  --timeout=300s

# Deploy application
echo "🚀 Deploying application..."
cd ../../../

# Apply Kubernetes manifests
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/postgres-pv.yaml
kubectl apply -f k8s/postgres-deployment.yaml

# Wait for PostgreSQL to be ready
echo "⏳ Waiting for PostgreSQL to be ready..."
kubectl wait --for=condition=ready pod -l app=postgres -n devops-app --timeout=300s

# Deploy backend and frontend
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/frontend-deployment.yaml

# Wait for deployments to be ready
echo "⏳ Waiting for application deployments to be ready..."
kubectl rollout status deployment/backend-deployment -n devops-app
kubectl rollout status deployment/frontend-deployment -n devops-app

# Apply ingress
kubectl apply -f k8s/ingress.yaml

# Deploy monitoring
echo "📊 Deploying monitoring stack..."
kubectl apply -f k8s/monitoring/prometheus-deployment.yaml
kubectl apply -f k8s/monitoring/grafana-deployment.yaml

# Get ingress IP
echo "🔍 Getting ingress IP address..."
INGRESS_IP=$(kubectl get service ingress-nginx-controller -n ingress-nginx -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

echo "✅ Deployment completed successfully!"
echo ""
echo "📋 Access Information:"
echo "  Application: http://$INGRESS_IP"
echo "  API: http://$INGRESS_IP/api"
echo "  Prometheus: http://$INGRESS_IP:9090"
echo "  Grafana: http://$INGRESS_IP:3000 (admin/admin)"
echo ""
echo "🔧 Next steps:"
echo "  1. Update your DNS to point to: $INGRESS_IP"
echo "  2. Configure SSL certificates"
echo "  3. Update application configuration as needed"