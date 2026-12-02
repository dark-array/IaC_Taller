param serverName string
param databaseName string
param location string

@allowed([
  'shared'
  'dedicated'
])
param dbMode string

param administratorLogin string

@secure()
param administratorPassword string

param tags object

var databaseSku = dbMode == 'shared'
  ? {
      name: 'Basic'
      tier: 'Basic'
      capacity: 5
    }
  : {
      name: 'S0'
      tier: 'Standard'
      capacity: 10
    }

resource server 'Microsoft.Sql/servers@2023-08-01-preview' = {
  name: serverName
  location: location
  tags: tags
  properties: {
    administratorLogin: administratorLogin
    administratorLoginPassword: administratorPassword
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
  }
}

// Permite conexiones desde servicios de Azure.
resource azureServicesRule 'Microsoft.Sql/servers/firewallRules@2023-08-01-preview' = {
  parent: server
  name: 'AllowAzureServices'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

resource database 'Microsoft.Sql/servers/databases@2023-08-01-preview' = {
  parent: server
  name: databaseName
  location: location
  tags: tags
  sku: databaseSku
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
  }
}

output databaseName string = database.name
output fullyQualifiedDomainName string = server.properties.fullyQualifiedDomainName
