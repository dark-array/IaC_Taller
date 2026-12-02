SHELL := /bin/bash
CLOUD ?= local
REPLICAS ?= 2
ALLOWED_CLOUDS := azure aws local
TF_DIR := infra/terraform/envs/$(CLOUD)
IMAGE_NAME := asistencia-api
IMAGE_TAG ?= latest

.PHONY: help run build plan deploy scale info destroy bicep-whatif bicep-deploy cf-dev cf-deploy validate-cloud

help:
	@echo "Targets: run build plan deploy scale info destroy bicep-whatif bicep-deploy cf-dev cf-deploy"
	@echo "CLOUD=azure|aws|local"

validate-cloud:
	@echo "$(ALLOWED_CLOUDS)" | grep -qw "$(CLOUD)" || (echo "CLOUD inválido: $(CLOUD). Use azure|aws|local"; exit 1)

run:
	docker compose up --build

build:
	dotnet build Asistencia.sln -c Release
	dotnet test Asistencia.sln -c Release --no-build
	docker build -t $(IMAGE_NAME):$(IMAGE_TAG) .

plan: validate-cloud
	cd $(TF_DIR) && terraform init -backend=false && terraform plan -var-file=dev.tfvars

deploy: validate-cloud build
	./deploy.sh $(CLOUD)

scale: validate-cloud
	cd $(TF_DIR) && terraform apply -auto-approve -var-file=dev.tfvars -var="min_replicas=$(REPLICAS)" -var="max_replicas=$(REPLICAS)"

info: validate-cloud
	@API_URL=$$(cd $(TF_DIR) && terraform output -raw api_url 2>/dev/null || echo http://localhost:8080); \
	echo "GET $$API_URL/info"; curl -sS "$$API_URL/info"; echo; \
	PUBLIC_URL=$$(cd $(TF_DIR) && terraform output -raw public_url 2>/dev/null || true); \
	if [ -n "$$PUBLIC_URL" ] && [ "$$PUBLIC_URL" != "$$API_URL" ]; then echo "GET $$PUBLIC_URL/info"; curl -sS "$$PUBLIC_URL/info"; echo; fi

destroy: validate-cloud
	cd $(TF_DIR) && terraform destroy -auto-approve -var-file=dev.tfvars

bicep-whatif:
	az deployment group what-if --resource-group rg-asistencia-dev --template-file infra/bicep/main.bicep --parameters infra/bicep/dev.bicepparam

bicep-deploy:
	az deployment group create --resource-group rg-asistencia-dev --template-file infra/bicep/main.bicep --parameters infra/bicep/dev.bicepparam

cf-dev:
	cd examples/cloudflare-worker && npm install && npm run db:migrate:local && npm run dev

cf-deploy:
	cd examples/cloudflare-worker && npm install && npm run db:migrate:remote && npm run deploy
