# Setup (OIDC, Cloudflare, dominios)

## Azure (OIDC para GitHub Actions)

1. Crear App Registration + Federated Credential apuntando a `repo:ORG/REPO:environment:dev` (y `prod`).
2. Asignar roles mínimos en la suscripción: Contributor (o más acotado a RG) + AcrPush si aplica.
3. Secrets del Environment en GitHub:
   - `AZURE_CLIENT_ID`
   - `AZURE_TENANT_ID`
   - `AZURE_SUBSCRIPTION_ID`

```bash
az ad app create --display-name gh-asistencia-iac
# Crear federated credential y role assignment según docs de azure/login
```

## AWS (OIDC)

1. Crear Identity Provider `token.actions.githubusercontent.com`.
2. Rol IAM con trust a ese IdP y políticas mínimas (ECR, ECS/App Runner, RDS, S3, Secrets Manager, VPC).
3. Secret `AWS_ROLE_ARN` y variable `AWS_REGION` en el Environment.

## Cloudflare

1. Crear API Token con permisos mínimos: Zone DNS Edit, Zone WAF Edit (si aplica), Account Cloudflare Workers Edit (solo para el ejemplo Wrangler).
2. Secret `CLOUDFLARE_API_TOKEN` en GitHub Environment (nunca en el repo).
3. Local: `export CLOUDFLARE_API_TOKEN=...` o `examples/cloudflare-worker/.dev.vars` (gitignored).

## Dominio

1. Zona DNS en Cloudflare.
2. En `dev.tfvars` / `prod.tfvars`: `enable_cloudflare = true`, `cloudflare_zone = "tudominio.com"`.
3. El módulo crea `asistencia.<zona>` proxied hacia `api_url`.

## Checklist antes del taller

- [ ] Suscripción Azure con cuota Container Apps + SQL
- [ ] Cuenta AWS con límites RDS/ECS
- [ ] Token Cloudflare + zona
- [ ] Environments `dev` y `prod` en GitHub (`prod` con reviewers)
- [ ] Desplegar Azure y AWS ~30 min antes (creación de DB es lenta)
