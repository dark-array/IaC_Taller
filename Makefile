SHELL := /bin/bash
CLOUD ?= local
REPLICAS ?= 3
ALLOWED_CLOUDS := azure aws local
TF_DIR := infra/terraform/envs/$(CLOUD)
IMAGE_NAME := asistencia-api
IMAGE_TAG ?= latest
VAR_FILE ?= dev.tfvars
CONFIRM ?=

.PHONY: help run build plan deploy scale scale-apply info destroy bicep-whatif bicep-deploy cf-dev cf-deploy validate-cloud fmt validate

help:
	@echo "Targets: run build plan deploy scale scale-apply info destroy fmt validate"
	@echo "CLOUD=azure|aws|local  REPLICAS=3  VAR_FILE=dev.tfvars"
	@echo "Regla: plan primero. apply/destroy solo con CONFIRM=yes|destroy"

validate-cloud:
	@echo "$(ALLOWED_CLOUDS)" | grep -qw "$(CLOUD)" || (echo "CLOUD inválido: $(CLOUD). Use azure|aws|local"; exit 1)

run:
	docker compose up --build

build:
	dotnet build Asistencia.sln -c Release
	dotnet test Asistencia.sln -c Release --no-build
	docker build -t $(IMAGE_NAME):$(IMAGE_TAG) .

fmt:
	terraform fmt -recursive infra/terraform

validate: validate-cloud
	cd $(TF_DIR) && terraform init -backend=false && terraform validate

plan: validate-cloud
	@test -f $(TF_DIR)/$(VAR_FILE) || (echo "Falta $(TF_DIR)/$(VAR_FILE). Copiá desde *.tfvars.example"; exit 1)
	cd $(TF_DIR) && terraform init -backend=false && terraform plan -var-file=$(VAR_FILE)

# Deploy NO aplica solo: muestra plan. Apply real: make deploy-apply CLOUD=... CONFIRM=yes
deploy: plan
	@echo "Revisá el plan arriba. Si OK: make deploy-apply CLOUD=$(CLOUD) CONFIRM=yes"

deploy-apply: validate-cloud
	@test "$(CONFIRM)" = "yes" || (echo "Abortado. Usá: make deploy-apply CLOUD=$(CLOUD) CONFIRM=yes"; exit 1)
	./deploy.sh $(CLOUD)

# Demo en vivo: solo plan de 1 -> N réplicas
scale: validate-cloud
	@test -f $(TF_DIR)/$(VAR_FILE) || (echo "Falta $(TF_DIR)/$(VAR_FILE). Copiá desde *.tfvars.example"; exit 1)
	cd $(TF_DIR) && terraform init -backend=false && \
	  terraform plan -var-file=$(VAR_FILE) -var="min_replicas=$(REPLICAS)" -var="max_replicas=$(REPLICAS)"
	@echo "Si el plan OK: make scale-apply CLOUD=$(CLOUD) REPLICAS=$(REPLICAS) CONFIRM=yes"

scale-apply: validate-cloud
	@test "$(CONFIRM)" = "yes" || (echo "Abortado. Usá CONFIRM=yes"; exit 1)
	cd $(TF_DIR) && terraform apply -auto-approve -var-file=$(VAR_FILE) \
	  -var="min_replicas=$(REPLICAS)" -var="max_replicas=$(REPLICAS)"

info: validate-cloud
	@API_URL=$$(cd $(TF_DIR) && terraform output -raw api_url 2>/dev/null || echo http://localhost:8080); \
	echo "GET $$API_URL/info"; curl -sS "$$API_URL/info"; echo; \
	PUBLIC_URL=$$(cd $(TF_DIR) && terraform output -raw public_url 2>/dev/null || true); \
	if [ -n "$$PUBLIC_URL" ] && [ "$$PUBLIC_URL" != "$$API_URL" ]; then echo "GET $$PUBLIC_URL/info"; curl -sS "$$PUBLIC_URL/info"; echo; fi

destroy: validate-cloud
	@test "$(CONFIRM)" = "destroy" || (echo "Abortado. Usá: make destroy CLOUD=$(CLOUD) CONFIRM=destroy"; exit 1)
	cd $(TF_DIR) && terraform plan -destroy -var-file=$(VAR_FILE)
	@echo "Si el plan de destroy OK, ejecutá: make destroy-apply CLOUD=$(CLOUD) CONFIRM=destroy"

destroy-apply: validate-cloud
	@test "$(CONFIRM)" = "destroy" || (echo "Abortado. Usá CONFIRM=destroy"; exit 1)
	cd $(TF_DIR) && terraform destroy -auto-approve -var-file=$(VAR_FILE)

bicep-whatif:
	az deployment group what-if --resource-group rg-asistencia-dev --template-file infra/bicep/main.bicep --parameters infra/bicep/dev.bicepparam

bicep-deploy:
	az deployment group create --resource-group rg-asistencia-dev --template-file infra/bicep/main.bicep --parameters infra/bicep/dev.bicepparam

cf-dev:
	cd examples/cloudflare-worker && npm install && npm run db:migrate:local && npm run dev

cf-deploy:
	cd examples/cloudflare-worker && npm install && npm run db:migrate:remote && npm run deploy
