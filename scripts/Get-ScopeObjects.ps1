#Requires -Version 5.1
<#
.SYNOPSIS
Lists an OU-scope inventory, with optional CSV export.
.DESCRIPTION
Reads objects under the supplied OU. Includes child OUs by default and
excludes the search-base OU itself. This is an AD OU inventory, not an
evaluation of every Connect filter or a report of successful cloud exports.
No AD objects are modified. CSV output never overwrites an existing file.
.PARAMETER SearchBase
The confirmed included OU. Defaults to HybridSyncPilot in corp.local.
.PARAMETER SearchScope
Subtree includes descendants; OneLevel includes direct children only.
.PARAMETER Server
An AD domain or domain controller. Defaults to corp.local.
.PARAMETER CsvPath
Optional CSV filename. Its parent folder must already exist.
.EXAMPLE
.\scripts\Get-ScopeObjects.ps1 | Format-Table Name, ObjectType, DistinguishedName -AutoSize -Wrap
.EXAMPLE
.\scripts\Get-ScopeObjects.ps1 -CsvPath .\evidence\ou-scope-inventory.csv
.NOTES
Requires the ActiveDirectory PowerShell module and permission to read the OU.
Validate in your lab before marking this script as tested.
.LINK
https://learn.microsoft.com/en-us/powershell/module/activedirectory/get-adobject
#>
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()]
    [string]$SearchBase = 'OU=HybridSyncPilot,DC=corp,DC=local',

    [ValidateSet('OneLevel', 'Subtree')]
    [string]$SearchScope = 'Subtree',

    [ValidateNotNullOrEmpty()]
    [string]$Server = 'corp.local',

    [ValidateNotNullOrEmpty()]
    [string]$CsvPath
)

$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory -ErrorAction Stop
$includedOU = Get-ADOrganizationalUnit -Identity $SearchBase -Server $Server -ErrorAction Stop

Write-Host 'OU-scope inventory'
Write-Host ('Search base: {0}' -f $includedOU.DistinguishedName)
Write-Host ('Search scope: {0}; AD server/domain: {1}' -f $SearchScope, $Server)
Write-Host ('Snapshot time (UTC): {0}' -f (Get-Date).ToUniversalTime().ToString('o'))
Write-Host 'OU membership alone does not prove sync eligibility or successful export.'

$query = @{
    LDAPFilter  = '(objectClass=*)'
    SearchBase  = $includedOU.DistinguishedName
    SearchScope = $SearchScope
    Server      = $Server
    ErrorAction = 'Stop'
}

$inventory = @(
    Get-ADObject @query |
        Where-Object { $_.DistinguishedName -ne $includedOU.DistinguishedName } |
        Sort-Object ObjectClass, Name, DistinguishedName |
        Select-Object @{ Name = 'InventoryType'; Expression = { 'OU-scope inventory' } },
            Name,
            @{ Name = 'ObjectType'; Expression = { $_.ObjectClass } },
            DistinguishedName
)

Write-Host ('Objects found: {0}' -f $inventory.Count)

if ($PSBoundParameters.ContainsKey('CsvPath')) {
    if ($inventory.Count -gt 0) {
        $inventory | Export-Csv -LiteralPath $CsvPath -NoTypeInformation -Encoding UTF8 -NoClobber -ErrorAction Stop
    }
    else {
        # Preserve the schema even when the OU contains no matching objects.
        [pscustomobject][ordered]@{
            InventoryType = ''
            Name = ''
            ObjectType = ''
            DistinguishedName = ''
        } | ConvertTo-Csv -NoTypeInformation |
            Select-Object -First 1 |
            Out-File -LiteralPath $CsvPath -Encoding UTF8 -NoClobber -ErrorAction Stop
    }
    Write-Host ('CSV saved: {0}' -f $CsvPath)
}

$inventory
