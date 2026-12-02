# Taller IaC — Asistencia multi-cloud

Demo universitaria (60 min): **la misma aplicación .NET** se despliega en Azure, AWS o local; la arquitectura cambia solo con parámetros. Cloudflare queda delante de cualquier destino.

> Repo **público a propósito**. No contiene secretos reales. Credenciales van en Key Vault / Secrets Manager / variables de entorno / GitHub Environments.

## Arquitectura

```mermaid
flowchart LR
  User[Usuario / Estudiantes] --> CF[Cloudflare DNS HTTPS WAF]
  CF -->|api_url activo| Azure[Azure Container Apps + SQL + Blob + Key Vault]
  CF -->|api_url activo| AWS[AWS ECS Fargate + RDS + S3 + Secrets Manager]
  Local[GitHub Codespaces] --> Docker[Docker Compose API + SQL + LocalStack]
```

| Destino | Cómputo | Datos | Archivos | Secretos |
|---------|---------|-------|----------|----------|
| `azure` | Container Apps | Azure SQL | Blob | Key Vault + MI |
| `aws` | ECS Fargate | RDS SQL Server | S3 | Secrets Manager |
| `local` | Docker | SQL Server container | LocalStack S3 | env / LocalStack |

## Requisitos

- Docker + .NET 8 SDK
- Terraform >= 1.9 (para plan/apply)
- Opcional: Azure CLI, AWS CLI, Node 20 + Wrangler, Bicep

## Arranque rápido (sin nube)

```bash
make run
# http://localhost:8080  → UI + /info + Swagger
```

```bash
make deploy CLOUD=local
make info CLOUD=local
make cf-dev   # ejemplo Wrangler en :8787
```

## Desplegar Azure / AWS

Ver [docs/SETUP.md](docs/SETUP.md) (OIDC + token Cloudflare). Luego:

```bash
make plan CLOUD=azure
make deploy CLOUD=azure
make scale CLOUD=azure REPLICAS=3
make destroy CLOUD=azure
```

Bicep (comparación):

```bash
make bicep-whatif
make bicep-deploy
```

## Guion del taller

Ver [DEMO.md](DEMO.md).

## Costo aproximado (dev)

- Azure: Container Apps consumo + SQL Basic/S0 + Storage + Key Vault ≈ pocos USD/día si se apaga.
- AWS: Fargate + RDS Express + S3 ≈ similar; **destruir al terminar**.
- Local / Codespaces: sin costo de nube (LocalStack).

Apagar: `make destroy CLOUD=...` en cada destino.

## Seguridad

- Cero secretos en git.
- Azure: Managed Identity. AWS: IAM role. Cloudflare: token mínimo + `.dev.vars` local.
- Roles de mínimo privilegio en los módulos Terraform/Bicep.
