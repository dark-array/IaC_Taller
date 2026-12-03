#!/usr/bin/env bash
set -euo pipefail
dotnet restore Asistencia.sln
dotnet tool install -g dotnet-ef || true
npm install -g wrangler@3 || true
pip install --user localstack awscli-local terraform-local || true
az bicep install || true
# Plantillas locales (sin secretos)
for env in azure aws local; do
  src="infra/terraform/envs/${env}/dev.tfvars.example"
  dst="infra/terraform/envs/${env}/dev.tfvars"
  if [[ -f "$src" && ! -f "$dst" ]]; then cp "$src" "$dst"; fi
done
cd examples/cloudflare-worker && npm install
echo "Codespace listo: make run | make plan CLOUD=local | make cf-dev"
echo "Secretos: solo nombres TF_VAR_* / CLOUDFLARE_API_TOKEN — nunca en git"
