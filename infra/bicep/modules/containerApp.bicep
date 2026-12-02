param appName string
param environmentName string
param location string
param image string
param minReplicas int
param maxReplicas int
param cpu string
param memory string
param identityResourceId string
param identityClientId string
param storageAccountName string
param sqlServerFqdn string
param keyVaultUri string
param logAnalyticsWorkspaceId string
param tags object

resource managedEnvironment 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: environmentName
  location: location
  tags: tags
  properties: {
    appLogsConfiguration: {
      destination: 'azure-monitor'
    }
  }
}

resource app 'Microsoft.App/containerApps@2024-03-01' = {
  name: appName
  location: location
  tags: tags
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${identityResourceId}': {}
    }
  }
  properties: {
    environmentId: managedEnvironment.id
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        allowInsecure: false
        targetPort: 8080
        transport: 'auto'
      }
    }
    template: {
      containers: [
        {
          name: 'asistencia'
          image: image
          env: [
            {
              name: 'CLOUD'
              value: 'azure'
            }
            {
              name: 'Storage__Provider'
              value: 'azure'
            }
            {
              name: 'Storage__AccountName'
              value: storageAccountName
            }
            {
              name: 'Sql__Server'
              value: sqlServerFqdn
            }
            {
              name: 'KeyVault__Uri'
              value: keyVaultUri
            }
            {
              name: 'AZURE_CLIENT_ID'
              value: identityClientId
            }
          ]
          resources: {
            cpu: json(cpu)
            memory: memory
          }
        }
      ]
      scale: {
        minReplicas: minReplicas
        maxReplicas: maxReplicas
      }
    }
  }
}

resource diagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'container-app-logs'
  scope: app
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    logs: [
      {
        category: 'ContainerAppConsoleLogs'
        enabled: true
      }
      {
        category: 'ContainerAppSystemLogs'
        enabled: true
      }
    ]
  }
}

output fqdn string = app.properties.configuration.ingress.fqdn
