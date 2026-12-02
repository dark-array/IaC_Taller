using './main.bicep'

param projectName = 'asistencia'
param environment = 'dev'
param location = 'eastus2'
param imageTag = 'dev'
param minReplicas = 0
param maxReplicas = 2
param cpu = '0.5'
param memory = '1Gi'
param dbMode = 'shared'
param owner = 'taller-iac'

// Definir SQL_ADMIN_PASSWORD antes de desplegar.
param sqlAdminPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD')
