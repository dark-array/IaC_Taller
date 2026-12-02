using './main.bicep'

param projectName = 'asistencia'
param environment = 'prod'
param location = 'eastus2'
param imageTag = '1.0.0'
param minReplicas = 2
param maxReplicas = 10
param cpu = '1.0'
param memory = '2Gi'
param dbMode = 'dedicated'
param owner = 'plataforma'

// Definir SQL_ADMIN_PASSWORD antes de desplegar.
param sqlAdminPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD')
