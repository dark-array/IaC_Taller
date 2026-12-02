targetScope = 'resourceGroup'

@description('Nombre corto del proyecto.')
@minLength(2)
@maxLength(20)
param projectName string

@description('Ambiente de despliegue.')
@allowed([
  'dev'
  'prod'
])
param environment string

@description('Región de Azure.')
param location string = resourceGroup().location

@description('Etiqueta de la imagen.')
param imageTag string

@minValue(0)
param minReplicas int

@minValue(1)
param maxReplicas int

@allowed([
  '0.25'
  '0.5'
  '0.75'
  '1.0'
  '1.25'
  '1.5'
  '1.75'
  '2.0'
])
param cpu string

@allowed([
  '0.5Gi'
  '1Gi'
  '1.5Gi'
  '2Gi'
  '3Gi'
  '4Gi'
])
param memory string

@description('shared usa Basic; dedicated usa S0.')
@allowed([
  'shared'
  'dedicated'
])
param dbMode string

@description('Responsable de los recursos.')
param owner string

@description('Contraseña SQL desde una variable segura.')
@secure()
param sqlAdminPassword string

var suffix = take(uniqueString(resourceGroup().id, projectName, environment), 6)
var baseName = toLower('${projectName}-${environment}')
var tags = {
  project: projectName
  environment: environment
  owner: owner
  managed_by: 'bicep'
}

module logAnalytics 'modules/logAnalytics.bicep' = {
  name: 'logAnalytics'
  params: {
    name: 'log-${take(baseName, 40)}-${suffix}'
    location: location
    tags: tags
  }
}

module identity 'modules/identity.bicep' = {
  name: 'identity'
  params: {
    name: 'id-${take(baseName, 50)}-${suffix}'
    location: location
    tags: tags
  }
}

module storage 'modules/storage.bicep' = {
  name: 'storage'
  params: {
    name: 'st${take(uniqueString(resourceGroup().id, baseName), 22)}'
    location: location
    identityPrincipalId: identity.outputs.principalId
    tags: tags
  }
}

module sql 'modules/sql.bicep' = {
  name: 'sql'
  params: {
    serverName: 'sql-${take(baseName, 45)}-${suffix}'
    databaseName: 'sqldb-${take(baseName, 45)}'
    location: location
    dbMode: dbMode
    administratorLogin: 'sqladminworkshop'
    administratorPassword: sqlAdminPassword
    tags: tags
  }
}

module keyVault 'modules/keyVault.bicep' = {
  name: 'keyVault'
  params: {
    name: 'kv-${take(baseName, 10)}-${suffix}'
    location: location
    identityPrincipalId: identity.outputs.principalId
    tags: tags
  }
}

module containerApp 'modules/containerApp.bicep' = {
  name: 'containerApp'
  params: {
    appName: 'ca-${take(baseName, 20)}-${suffix}'
    environmentName: 'cae-${take(baseName, 18)}-${suffix}'
    location: location
    image: 'acr.azurecr.io/asistencia:${imageTag}'
    minReplicas: minReplicas
    maxReplicas: maxReplicas
    cpu: cpu
    memory: memory
    identityResourceId: identity.outputs.id
    identityClientId: identity.outputs.clientId
    storageAccountName: storage.outputs.name
    sqlServerFqdn: sql.outputs.fullyQualifiedDomainName
    keyVaultUri: keyVault.outputs.uri
    logAnalyticsWorkspaceId: logAnalytics.outputs.id
    tags: tags
  }
}

output containerAppUrl string = 'https://${containerApp.outputs.fqdn}'
output keyVaultName string = keyVault.outputs.name
output storageAccountName string = storage.outputs.name
output sqlServerFqdn string = sql.outputs.fullyQualifiedDomainName
