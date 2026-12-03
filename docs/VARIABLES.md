# Variables y secrets — solo nombres

Copiá `dev.tfvars.example` → `dev.tfvars` (gitignored). Los valores sensibles van por entorno.

## Terraform (todos los CLOUD)

| Nombre | Dónde |
|--------|--------|
| `min_replicas` / `max_replicas` / `cpu` / `memory` / `db_mode` / `enable_cloudflare` | `dev.tfvars` |
| `TF_VAR_sql_admin_password` | Azure (shell / Codespaces secret) |
| `TF_VAR_db_admin_password` | AWS |
| `TF_VAR_local_connection_string` | local (opcional si Compose ya la define) |
| `CLOUDFLARE_API_TOKEN` | shell / GitHub / Codespaces |
| `cloudflare_zone` | zona en Cloudflare, ej. `midominio.com` |
| `cloudflare_record_name` | subdominio: `asistencia-azure` / `asistencia-aws` |
| `enable_cloudflare` | `true` para crear el DNS proxied |
| `ARM_SUBSCRIPTION_ID` / `ARM_TENANT_ID` / `ARM_CLIENT_ID` | si usás SP; preferí `az login` |
| `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` / `AWS_REGION` | o `aws configure` / SSO |
| LocalStack | `AWS_ACCESS_KEY_ID=test` `AWS_SECRET_ACCESS_KEY=test` |

## GitHub Actions (Environments `dev` / `prod`)

| Nombre |
|--------|
| `AZURE_CLIENT_ID` |
| `AZURE_TENANT_ID` |
| `AZURE_SUBSCRIPTION_ID` |
| `AWS_ROLE_ARN` |
| `CLOUDFLARE_API_TOKEN` |
| Variable `AWS_REGION` |

## App en runtime (inyectados por la nube)

| Nombre |
|--------|
| `ConnectionStrings__Asistencia` (desde Key Vault / Secrets Manager) |
| `Storage__Provider` / `CLOUD` / `REGION` / `APP_VERSION` |
