# PoshIssuesCosmosDB
PoshIssuesCosmosDB is a companion module to [PoshIssues](https://nylandertech.github.io/PoshIssues/).
It provides the ability to Read and Write IssuesFix objects to an Azure CosmosDB.

Maintained and developed by Josh at Nylander Technologies.

# CosmosDB
Azure CosmosDB is a no-sql database hosted in Azure.  It makes it easy to store, search and retrieve JSON objects as a low cost.

This module uses the [CosmosDB](https://www.powershellgallery.com/packages/CosmosDB/7.0.0) [GitHub project site](https://github.com/PlagueHO/CosmosDB) by Daniel Scott-Raynsford for manipulating the database.

See [documentation]() for details on how this module works.

You can manage the CosmosDB collection in the Azure Portal or via the Microsoft [Az.CosmosDB](https://www.powershellgallery.com/packages/Az.CosmosDB) module, which is not included in this module's depedencies.

## Connecting to CosmosDB
The below cmdlets require a CosmosDB Context object (connection) and a Collection object (database).

To create the connection we use the New-CosmosDbContext cmdlet.  There are a number of options for creating the context.

See [Working with Contexts](https://github.com/PlagueHO/CosmosDB/blob/main/docs/user-guide.md#working-with-contexts) in the CosmosDB module User Guid for how to create a context object.

Example (from CosmosDB User Guide):
```powershell
# Get an OAuth2 resource token from Entra ID for the Cosmos DB account.
# This will use the currently logged in user to authenticate to Entra ID to
# get the token.
$entraIdOAuthToken = Get-CosmosDbEntraIdToken -Endpoint 'https://MyAzureCosmosDB.documents.azure.com'

$newCosmosDbContextParams  = @{
    Account      = 'MyAzureCosmosDB'
    EntraIdToken = $entraIdOAuthToken
}
$accountContext = New-CosmosDbContext @newCosmosDbContextParams
Get-CosmosDbCollection -Context $accountContext -Id MyNewCollection
```


# cmdlets
+ [Write-IssueFixToCosmosDB](./PoshIssuesCosmosDB/Write-IssueFixToCosmosDB.md)
+ [Read-IssueFixFromCosmosDB](./PoshIssuesCosmosDB/Read-IssueFixFromCosmosDB.md)
+ [Remove-IssueFixFromCosmosDB](./PoshIssuesCosmosDB/Remove-IssueFixFromCosmosDB.md)