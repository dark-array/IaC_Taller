#!/usr/bin/env bash
set -euo pipefail
dotnet restore Asistencia.sln
dotnet tool install -g dotnet-ef || true
npm install -g wrangler@3 || true
pip install --user localstack awscli-local terraform-local || true
az bicep install || true
cd examples/cloudflare-worker && npm install
echo "Codespace listo: make run | make deploy CLOUD=local | make cf-dev"
