# Worker de asistencia: Wrangler vs Terraform

Ejemplo para desplegar un Worker con assets estáticos, D1 y un cron. Wrangler
gestiona el ciclo de desarrollo del Worker; Terraform gestiona infraestructura
Cloudflare con estado y reconciliación.

> Bicep es IaC declarativo para Azure y no administra recursos de Cloudflare.
> En talleres multicloud sirve para comparar conceptos, pero para Cloudflare se
> debe usar el proveedor de Terraform.

## Comparación

| Capacidad | Terraform / Bicep | Wrangler |
|---|---|---|
| Declarar | Recursos completos en HCL / Bicep | Worker y bindings en `wrangler.toml` |
| Plan / what-if | `terraform plan` / `az deployment ... what-if` | No tiene un plan real; `--dry-run` valida y genera el paquete |
| Apply | `terraform apply` / despliegue Bicep | `wrangler deploy` |
| Estado | Terraform mantiene state; Azure mantiene recursos desplegados | No mantiene un state completo de infraestructura |
| Drift | Detectable al planificar o consultar Azure | No ofrece detección integral de drift |
| Destroy | `terraform destroy` / eliminación declarada en Azure | Puede borrar recursos puntuales, pero no ofrece un destroy completo del conjunto |
| Secretos | Referencias a vaults, variables sensibles y secretos del pipeline | `wrangler secret`; `.dev.vars` solo para desarrollo local |

Wrangler despliega la configuración declarada del Worker, pero no sustituye un
motor IaC: no ofrece plan real, estado completo ni destrucción integral. Para
administrar el ciclo de vida completo de recursos Cloudflare, use el
[proveedor de Cloudflare para Terraform](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs).

## Preparación

```bash
npm install
wrangler d1 create asistencia_db
```

Reemplace `PLACEHOLDER_D1_DATABASE_ID` en `wrangler.toml` por el identificador
devuelto. No agregue un `account_id` ni credenciales al repositorio.

## Desarrollo local

```bash
npm run db:migrate:local
npm run dev
```

Abra `http://localhost:8787`.

## Despliegue

```bash
npm run check
npm run db:migrate:remote
npm run deploy
```

Configure secretos con `wrangler secret put NOMBRE`; no los declare en
`wrangler.toml`.
