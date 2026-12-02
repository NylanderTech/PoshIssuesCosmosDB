enum IssueFixStatus {
    Ready
    Pending
    Complete
    Error
    Canceled
    Hold
    Scheduled
}

enum IssueFixPriority {
        Low
        Medium
        High
}

# Module cmdlets for working with IssueFixes in Azure Cosmos DB


# Write-IssueFixesToCosmosDB - Write a list of IssueFixes to Cosmos DB
<#
.SYNOPSIS
Writes (saves) an IssueFix object to a Cosmos DB collection as a document.

.DESCRIPTION
Writes (saves) an IssueFix object to a Cosmos DB collection as a document.

.PARAMETER Fix
IssueFix object(s), typically passed via the pipeline, to be written to the Cosmos DB collection.

.PARAMETER CollectionName
A string representing the name of the collection to save the IssueFix to.

.PARAMETER DbContext
A CosmosDB context object to be used to save the IssueFix to the database.

.PARAMETER NoClobber
Switch to prevent an existing file from being overwritten, otherwise by default, the existing file is overwritten.

.PARAMETER PassThru
Use PassThru switch with NoClobber to get all Fixes passed thru, otherwise only Fixes written are passed thru.

.INPUTS
IssueFix 

.OUTPUTS
IssueFix The fix object(s) passed through the cmdlet

#>
function Write-IssueFixToCosmosDB {
	[CmdletBinding(SupportsShouldProcess=$true)]
	Param(
        [Parameter(Mandatory=$true,Position=0,ValueFromPipeline=$true,ValueFromPipelineByPropertyName=$false)]
        [PSObject] $Fix,
        [Parameter(Mandatory=$true,Position=1,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [String] $CollectionName,
        [Parameter(Mandatory=$true,Position=2,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [PSObject] $DbContext,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [Switch] $NoClobber,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [Switch] $PassThru,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [String] $CustomPartitionKeyValue
	)
	Process {
        #Make sure we got a fix passed
        if ($Fix.PSObject.TypeNames[0] -eq 'PoshIssues.Fix') {
            if ($CustomPartitionKeyValue) {
                $_partitionKey = $CustomPartitionKeyValue
            } else {
                $_partitionKey = $Fix.checkName
            }

            # Add URI property to fix object to indicate where it was saved in Cosmos DB
            $_url = "$($DbContext.BaseUri)$(Get-CosmosDbDocumentResourcePath -Database $DbContext.Database -CollectionId $CollectionName -Id $Fix.Id)"

            # Determine if a document with the same ID already exists in the collection, if so, update it, otherwise create a new document.
            $_found = $true
            try {
                Get-CosmosDBDocument -Context $DbContext -CollectionId $CollectionName -Id $Fix.Id -PartitionKey $_partitionKey -ErrorAction SilentlyContinue | Out-Null
            } catch {
                $_found = $false
                if ($_.Exception.Message -like "*404*") {
                    Write-Verbose "Fix with ID '$($Fix.Id)' does not exist in collection '$CollectionName'."
                } else {
                    Write-Verbose "Error checking for existing document with ID '$($Fix.Id)' in collection '$CollectionName': $($_.Exception.Message)"
                    throw $_
                }
            }

            if ($_found) {
                Write-Verbose "Fix with ID '$($Fix.Id)' already exists in collection '$CollectionName'."
                If ($NoClobber) {
                    Write-Verbose "NoClobber is set, skipping save."
                } else {
                    Write-Verbose "Updating existing document with ID '$($Fix.Id)' in collection '$CollectionName'."
                    Add-Member -InputObject $Fix -MemberType NoteProperty -Name "URI" -Value $_url -Force
                    $_json = Convert-IssueFixToJson -Fix $Fix
                    Set-CosmosDBDocument -Context $DbContext -CollectionId $CollectionName -Id $Fix.Id -PartitionKey $_partitionKey -DocumentBody $_json | Out-Null
                }
            } else {
                Write-Verbose "Fix with ID '$($Fix.Id)' does not exist in collection '$CollectionName'.  Adding it."
                Add-Member -InputObject $Fix -MemberType NoteProperty -Name "URI" -Value $_url -Force
                $_json = Convert-IssueFixToJson -Fix $Fix
                New-CosmosDBDocument -Context $DbContext -CollectionId $CollectionName -PartitionKey $_partitionKey -DocumentBody $_json | Out-Null
            }
            if ($PassThru) {
                Write-Output $Fix
            }
        } else {
            Write-Error "The object passed to Write-IssueFix is not of type 'PoshIssues.Fix'."
        }
	}
}


#Read-IssueFixesFromCosmosDB - Read a list of IssueFixes from Cosmos DB
<#
.SYNOPSIS
Reads an IssueFix object from an Azure Cosmos DB collection.

.DESCRIPTION
Reads an IssueFix object from an Azure Cosmos DB collection.

.PARAMETER CollectionName
A string representing the name of the collection to save the IssueFix to.

.PARAMETER DbContext
A CosmosDB context object to be used to save the IssueFix to the database.

.PARAMETER iD
Optional. The ID of the IssueFix object to read from the Cosmos DB collection.

.PARAMETER isPending
Switch to return only IssueFix objects where status is Pending.

.PARAMETER isComplete
Switch to return only IssueFix objects where status is Complete.

.PARAMETER isReady
Switch to return only IssueFix objects where status is Ready.

.PARAMETER isError
Switch to return only IssueFix objects where status is Error.

.PARAMETER isCanceled
Switch to return only IssueFix objects where status is Canceled.

.OUTPUTS
IssueFix The fix object(s) read from file system

#>
function Read-IssueFixFromCosmosDB {
    [CmdletBinding(SupportsShouldProcess=$false)]
    Param(
        [Parameter(Mandatory=$true,Position=0,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [PSObject] $DbContext,
        [Parameter(Mandatory=$true,Position=1,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [String] $CollectionName,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [String] $iD,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [Switch] $isPending,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [Switch] $isComplete,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [Switch] $isReady,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [Switch] $isError,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [Switch] $isCanceled,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [Switch] $isHold,
        [Parameter(Mandatory=$false,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [Switch] $isScheduled
        
    )
    Process {
        # Build the query to retrieve documents from Cosmos DB based on the provided parameters
        if ($iD) {
            $_query = "SELECT * FROM $CollectionName c WHERE (c.id = '" + $iD + "$')"
        } elseif ($isPending) {
            $_query = "SELECT * FROM $CollectionName c WHERE (c.statusInt = " + [int][IssueFixStatus]::Pending + ")"
        } elseif ($isComplete) {
            $_query = "SELECT * FROM $CollectionName c WHERE (c.statusInt = " + [int][IssueFixStatus]::Complete + ")"
        } elseif ($isReady) {
            $_query = "SELECT * FROM $CollectionName c WHERE (c.statusInt = " + [int][IssueFixStatus]::Ready + ")"
        } elseif ($isError) {
            $_query = "SELECT * FROM $CollectionName c WHERE (c.statusInt = " + [int][IssueFixStatus]::Error + ")"
        } elseif ($isCanceled) {
            $_query = "SELECT * FROM $CollectionName c WHERE (c.statusInt = " + [int][IssueFixStatus]::Canceled + ")"
        } elseif ($isHold) {
            $_query = "SELECT * FROM $CollectionName c WHERE (c.statusInt = " + [int][IssueFixStatus]::Hold + ")"
        } elseif ($isScheduled) {
            $_query = "SELECT * FROM $CollectionName c WHERE (c.statusInt = " + [int][IssueFixStatus]::Scheduled + ")"
        } else {
            $_query = "SELECT * FROM $CollectionName c"
        }

        Write-Verbose "Querying Cosmos DB collection '$CollectionName' with query: $_query"

        # Get all documents from the specified collection in Cosmos DB
        $_result = Get-CosmosDbDocument -Context $DbContext -CollectionId $CollectionName -Query $_query -QueryEnableCrossPartition $true -Verbose

        Write-Verbose "Retrieved $($_result.Count) documents from collection '$CollectionName'."
        # Convert each document to an IssueFix object and output it
        foreach ($doc in $_result) {
            $_fix = Convert-JsonToIssueFix -JsonObject $doc
            Write-Output $_fix
        }
    }
}

#Remove-IssueFixesFromCosmosDB - Remove a list of IssueFixes from Cosmos DB
<#
.SYNOPSIS
Removes (deletes) an IssueFix object from the Azure Cosmos DB.

.DESCRIPTION
Removes (deletes) an IssueFix object from the Azure Cosmos DB.

.PARAMETER Fix
IssueFix object(s), typically passed via the pipeline, to be removed from the database.

.PARAMETER CollectionName
A string representing the name of the collection to remove the IssueFix from.

.PARAMETER DbContext
A CosmosDB context object to be used to remove the IssueFix from the database.

.INPUTS
IssueFix 

.OUTPUTS
IssueFix The fix object(s) passed through the cmdlet

#>
function Remove-IssueFixFromCosmosDB {
    [CmdletBinding(SupportsShouldProcess=$false)]
    Param(
        [Parameter(Mandatory=$true,Position=0,ValueFromPipeline=$true,ValueFromPipelineByPropertyName=$false)]
        [PSObject] $Fix,
        [Parameter(Mandatory=$true,Position=0,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [PSObject] $DbContext,
        [Parameter(Mandatory=$true,Position=1,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [String] $CollectionName
    )
    Process {
        #Make sure we got a fix passed
        if ($Fix.PSObject.TypeNames[0] -eq 'PoshIssues.Fix') {
            $_partitionKey = $Fix.checkName

            Write-Verbose "Removing document with ID '$($Fix.Id)' from collection '$CollectionName'."
            Remove-CosmosDBDocument -Context $DbContext -CollectionId $CollectionName -Id $Fix.Id -PartitionKey $_partitionKey -Verbose

            Write-Verbose "Document with ID '$($Fix.Id)' removed from collection '$CollectionName'."
        } else {
            Write-Error "The object passed to Remove-IssueFix is not of type 'PoshIssues.Fix'."
        }
    }
}
#TODO: Move-IssueFixesInCosmosDB - Move a list of IssueFixes in Cosmos DB from one collection to another collection
<#
TODO: This needs major re-think.  Not same as moving file and renaming it.
What is the goal and how can it best be achieved?
Do I need to consider diferrent partition keying?
Should I read the fix from the original or just delete it and trust the fix passed is accurate?
#>
<#
.SYNOPSIS
Moves an IssueFix object in the file system.

.DESCRIPTION
Moves an IssueFix object in the file system.  File must have previousely been written to file system.  Can use the path information from the fix if present and passed through pipeline.  Just performas a move-item.

.PARAMETER Fix
IssueFix object(s), typically passed via the pipeline, to be moved to archive location.

.PARAMETER DatabasePath
A string path representing the folder to use as a simple database.  The IssueFix files will be moved to an Archive folder under the Fixes folder and the filename will be appended with the current datatime.  Folders will be created as needed.  If the IssueFix has already been saved once, the cmdlet can get the value from the pipeline object.

.PARAMETER Path
A string path representing the path and file name to current JSON file.  If the IssueFix has already been saved once, the cmdlet can get the value from the pipeline object.

.PARAMETER Path
A string path representing the path and file name to move the file to.

.PARAMETER Force
Switch to force overwritting any existing file.

.INPUTS
IssueFix 

.OUTPUTS
IssueFix The fix object(s) passed through the cmdlet

#>
function Move-IssueFixFromCosmosDB {
    [CmdletBinding(SupportsShouldProcess=$false)]
    Param(
        [Parameter(Mandatory=$true,Position=0,ValueFromPipeline=$true,ValueFromPipelineByPropertyName=$false)]
        [PSObject] $Fix,
        [Parameter(Mandatory=$true,Position=1,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [PSObject] $DbContext,
        [Parameter(Mandatory=$true,Position=2,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [String] $FromCollectionName,
        [Parameter(Mandatory=$true,Position=3,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [String] $ToCollectionName,
        [Parameter(Mandatory=$true,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [String] $CustomFromPartitionKeyValue,
        [Parameter(Mandatory=$true,ValueFromPipeline=$false,ValueFromPipelineByPropertyName=$false)]
        [String] $CustomToPartitionKeyValue
    )
    Process {
        #Make sure we got a fix passed
        if ($Fix.PSObject.TypeNames[0] -eq 'PoshIssues.Fix') {
            Write-Verbose "Moving document with ID '$($Fix.Id)' from collection '$FromCollectionName' to collection '$ToCollectionName'."            
            #TODO: Should I read the fix from the original or just delete it and trust the fix passed is accurate?

            #Use _statusDateTimeUTC for partition key in ToCollectionName and checkName for FromCollectionName unless overridden by CustomFromPartitionKeyValue and CustomToPartitionKeyValue parameters
            if ($CustomFromPartitionKeyValue) {
                $_fromPartitionKey = $CustomFromPartitionKeyValue
            } else {
                $_fromPartitionKey = $Fix.checkName
            }
            if ($CustomToPartitionKeyValue) {
                $_toPartitionKey = $CustomToPartitionKeyValue
            } else {
                $_toPartitionKey = $Fix._statusDateTimeUTC
            }

            # Add to ToCollectionName
            Write-IssueFixToCosmosDB -Fix $Fix -CollectionName $ToCollectionName -DbContext $DbContext -PartitionKeyValue $_toPartitionKey
            
            # Remove from FromCollectionName
            Remove-IssueFixFromCosmosDB -Fix $Fix -CollectionName $FromCollectionName -DbContext $DbContext -PartitionKeyValue $_fromPartitionKey
        }
    }
}
