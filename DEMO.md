# Guion DEMO — Taller IaC (40 min + 5 cierre + 15 Q&A)

## Antes del taller (30 min previos)

1. `make deploy CLOUD=azure` y `make deploy CLOUD=aws` (las DB tardan).
2. Verificar `/info` en ambos y `public_url` de Cloudflare.
3. Abrir Codespace de prueba.
4. Tener un PR de ejemplo con cambio de `min_replicas`.

## Si algo falla

| Síntoma | Acción rápida |
|---------|----------------|
| SQL no healthy en Compose | Esperar 40s; reiniciar servicio `sql` |
| ACR/ECR push falla | Revisar login OIDC / `ACR_NAME` / región |
| Cloudflare 522 | Origen caído; mostrar `api_url` directo |
| Plan local falla | `terraform init -backend=false`; LocalStack arriba |
| Wrangler error token | Solo demo local: `make cf-dev` |

---

### 1. Problema ClickOps (2 min)

**Decir:** Crear a mano RG, SQL, storage, DNS es frágil e irreproducible.  
**Mostrar:** Portal Azure / consola AWS (sin crear nada).  
**Beneficio:** Motivación de IaC.

### 2. Reproducibilidad (4 min)

```bash
make deploy CLOUD=azure
# Abrir api_url/info
```

**Ver:** `nube: azure`, host, versión.  
**Decir:** Un comando recrea el entorno.

### 3. Previsibilidad — plan (4 min)

Cambiar `min_replicas` 1 → 3 en `infra/terraform/envs/azure/dev.tfvars`.

```bash
make plan CLOUD=azure
```

**Ver:** diff antes de aplicar.  
**Decir:** Plan = contrato de cambio.

### 4. Escalado (3 min)

```bash
make scale CLOUD=azure REPLICAS=3
# refrescar /info varias veces
```

**Ver:** hosts distintos si hay varias réplicas.

### 5. Aislamiento DB (3 min)

Cambiar `db_mode = "dedicated"` y `make plan CLOUD=azure`.  
**Ver:** SKU/recursos DB distintos en el plan.

### 6. Portabilidad (5 min)

```bash
make deploy CLOUD=aws
# o make deploy CLOUD=local
```

**Ver:** misma UI; `/info` cambia de nube.  
**Decir:** app sin SDKs de nube en la lógica de negocio.

### 7. Misma URL, otra nube (3 min)

Con `enable_cloudflare=true`, cambiar origen (Azure→AWS) y aplicar.  
**Ver:** `asistencia.<dominio>/info` refleja la nueva nube.  
**Decir:** DNS como código.

### 8. Entorno como código (3 min)

Abrir Codespace → herramientas ya instaladas → `make deploy CLOUD=local`.  
**Decir:** onboarding en minutos.

### 9. IaC sin Terraform — Wrangler (4 min)

```bash
make cf-dev
```

Abrir `examples/cloudflare-worker/wrangler.toml` y README comparativo.  
**Decir:** Wrangler declara y despliega, pero no tiene plan/estado/destroy total como Terraform.

### 10. Seguridad (2 min)

Buscar en el repo: no hay tokens. Mostrar `.gitignore` y Key Vault / Secrets Manager en módulos.  
**Decir:** repo público ≠ secretos públicos.

### 11. Versionado y revisión (2 min)

Abrir PR de CI con comentario del plan.  
**Decir:** infra se revisa como código.

### 12. Bicep vs Terraform (3 min)

Poner lado a lado `infra/bicep/modules/storage.bicep` y el recurso Storage en Terraform Azure.  
`make bicep-whatif`.

### 13. Control de costos (2 min)

```bash
make destroy CLOUD=azure
make destroy CLOUD=aws
```

**Decir:** destruir es parte del ciclo IaC.

### Cierre (5 min)

Repetir beneficios: reproducibilidad, previsibilidad, portabilidad, seguridad, costo. Abrir Q&A.
