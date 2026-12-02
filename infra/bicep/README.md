# Taller de IaC con Azure Bicep

Despliega Container Apps, Azure SQL, Storage, Key Vault, identidad administrada y Log Analytics.

## Requisitos

- Azure CLI con Bicep.
- Un grupo de recursos existente.
- Permisos para crear recursos y asignar roles.
- Una imagen accesible basada en `acr.azurecr.io/asistencia:tag`.

## Preparación

```powershell
az login
az group create --name rg-asistencia-dev --location eastus2
$env:SQL_ADMIN_PASSWORD = Read-Host "Contraseña SQL" -MaskInput
```

La contraseña se lee desde la variable de entorno y no se guarda en archivos.

## Revisar cambios

```powershell
az deployment group what-if `
  --resource-group rg-asistencia-dev `
  --template-file main.bicep `
  --parameters dev.bicepparam
```

## Desplegar

```powershell
az deployment group create `
  --name asistencia-dev `
  --resource-group rg-asistencia-dev `
  --template-file main.bicep `
  --parameters dev.bicepparam
```

Para producción, use `prod.bicepparam` y otro grupo de recursos.
