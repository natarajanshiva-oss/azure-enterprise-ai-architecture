targetScope = 'subscription'

@minLength(1)
@maxLength(64)
@description('Name of the environment (e.g., dev, prod)')
param environmentName string

@minLength(1)
@description('Primary Azure region for all resources')
param location string

var resourceToken = toLower(uniqueString(subscription().id, environmentName, location))

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-${environmentName}-finserv-ai'
  location: location
  tags: {
    'azd-env-name': environmentName
    'domain': 'finserv-compliance'
    'security-posture': 'zero-trust-rbac'
  }
}

module foundation './core/foundation.bicep' = {
  name: 'foundation'
  scope: rg
  params: {
    location: location
    resourceToken: resourceToken
  }
}

output AZURE_LOCATION string = location
output AZURE_RESOURCE_GROUP string = rg.name
output KEY_VAULT_NAME string = foundation.outputs.keyVaultName
output MANAGED_IDENTITY_NAME string = foundation.outputs.managedIdentityName
