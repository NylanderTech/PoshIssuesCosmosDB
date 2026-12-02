---
document type: cmdlet
external help file: PoshIssuesCosmosDB-Help.xml
HelpUri: ''
Locale: en-US
Module Name: PoshIssuesCosmosDB
ms.date: 12/01/2026
PlatyPS schema version: 2024-05-01
title: Remove-IssueFixFromCosmosDB
---

# Remove-IssueFixFromCosmosDB

## SYNOPSIS

Removes (deletes) an IssueFix object from the Azure Cosmos DB.

## SYNTAX

### __AllParameterSets

```
Remove-IssueFixFromCosmosDB [-Fix] <psobject> [-DbContext] <psobject> [-CollectionName] <string>
```

## DESCRIPTION

Removes (deletes) an IssueFix object from the Azure Cosmos DB.

## PARAMETERS

### -CollectionName

{{ Fill CollectionName Description }}

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DbContext

{{ Fill DbContext Description }}

```yaml
Type: System.Management.Automation.PSObject
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Fix

{{ Fill Fix Description }}

```yaml
Type: System.Management.Automation.PSObject
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.Management.Automation.PSObject

{{ Fill in the Description }}

## OUTPUTS

### System.Object

{{ Fill in the Description }}

## NOTES

{{ Fill in the Notes }}

## RELATED LINKS

{{ Fill in the related links here }}

