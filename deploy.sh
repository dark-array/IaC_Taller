#!/usr/bin/env bash
set -euo pipefail

CLOUD="${1:-}"
if [[ -z "$CLOUD" ]]; then
  echo "Uso: ./deploy.sh azure|aws|local"
  exit 1
fi

case "$CLOUD" in
  azure|aws|local) ;;
  *) echo "CLOUD inválido: $CLOUD"; exit 1 ;;
esac

ROOT="$(cd "$(dirname "$0")" && pwd)"
TF_DIR="$ROOT/infra/terraform/envs/$CLOUD"
IMAGE_TAG="${IMAGE_TAG:-$(git rev-parse --short HEAD 2>/dev/null || echo latest)}"
export DEPLOYED_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

echo "==> Build & test"
dotnet build "$ROOT/Asistencia.sln" -c Release
dotnet test "$ROOT/Asistencia.sln" -c Release --no-build
docker build -t "asistencia-api:${IMAGE_TAG}" "$ROOT"

if [[ "$CLOUD" == "local" ]]; then
  echo "==> Local: Docker Compose + Terraform LocalStack"
  docker compose -f "$ROOT/docker-compose.yml" up -d --build
  (cd "$TF_DIR" && terraform init -backend=false && terraform apply -auto-approve -var-file=dev.tfvars -var="image_tag=${IMAGE_TAG}")
  echo "API local: http://localhost:8080/info"
  exit 0
fi

if [[ "$CLOUD" == "azure" ]]; then
  echo "==> Push ACR + Terraform Azure"
  ACR_NAME="${ACR_NAME:-}"
  if [[ -z "$ACR_NAME" ]]; then
    echo "Defina ACR_NAME (nombre del registry) o despliegue primero el módulo Azure."
  else
    az acr login --name "$ACR_NAME"
    docker tag "asistencia-api:${IMAGE_TAG}" "${ACR_NAME}.azurecr.io/asistencia-api:${IMAGE_TAG}"
    docker push "${ACR_NAME}.azurecr.io/asistencia-api:${IMAGE_TAG}"
  fi
fi

if [[ "$CLOUD" == "aws" ]]; then
  echo "==> Push ECR + Terraform AWS"
  AWS_ACCOUNT_ID="${AWS_ACCOUNT_ID:-$(aws sts get-caller-identity --query Account --output text)}"
  AWS_REGION="${AWS_REGION:-us-east-1}"
  ECR_URI="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/asistencia-api"
  aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
  aws ecr describe-repositories --repository-names asistencia-api --region "$AWS_REGION" >/dev/null 2>&1 || \
    aws ecr create-repository --repository-name asistencia-api --region "$AWS_REGION" >/dev/null
  docker tag "asistencia-api:${IMAGE_TAG}" "${ECR_URI}:${IMAGE_TAG}"
  docker push "${ECR_URI}:${IMAGE_TAG}"
fi

echo "==> Terraform apply ($CLOUD)"
(cd "$TF_DIR" && terraform init && terraform apply -auto-approve -var-file=dev.tfvars -var="image_tag=${IMAGE_TAG}")

ENABLE_CF="$(cd "$TF_DIR" && terraform output -raw enable_cloudflare 2>/dev/null || echo false)"
if [[ "$ENABLE_CF" == "true" ]]; then
  echo "==> Cloudflare DNS ya se actualiza desde el módulo Terraform si enable_cloudflare=true"
fi

API_URL="$(cd "$TF_DIR" && terraform output -raw api_url)"
echo "Listo. /info -> ${API_URL}/info"
