#Requires -Version 5.1
<#
.SYNOPSIS
Displays an Entra Connect service, scheduler and connector-activity snapshot.
.DESCRIPTION
Reads local status without starting a cycle or changing configuration.
Idle activity is a point-in-time observation, not evidence of a successful
previous export. Review Operations in Synchronization Service Manager for
completed runs and object-level errors.
.EXAMPLE
.\scripts\Get-SyncStatus.ps1
.NOTES
Use 64-bit Windows PowerShell 5.1 on the Entra Connect Sync server.
Validate in your lab before marking this script as tested.
.LINK
https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sync-feature-scheduler
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

if ($PSVersionTable.PSEdition -ne 'Desktop' -or -not [Environment]::Is64BitProcess) {
    throw 'Use 64-bit Windows PowerShell 5.1 on the Entra Connect Sync server.'
}

Write-Host ('Computer: {0}' -f $env:COMPUTERNAME)
Write-Host ('Snapshot time (UTC): {0}' -f (Get-Date).ToUniversalTime().ToString('o'))

$syncService = Get-Service -Name ADSync -ErrorAction Stop
Write-Host 'ADSync service'
$syncService | Select-Object Name, DisplayName, Status | Format-List

if ($syncService.Status -ne 'Running') {
    Write-Warning 'The ADSync service is not running. Scheduler and connector activity were not queried.'
    return
}

Import-Module ADSync -ErrorAction Stop
Write-Host 'Scheduler settings'
Get-ADSyncScheduler -ErrorAction Stop | Format-List *

Write-Host 'Current connector activity'
$activeConnectors = @(Get-ADSyncConnectorRunStatus -ErrorAction Stop)
if ($activeConnectors.Count -eq 0) {
    Write-Host 'No connector was running at the time of this query.'
}
else {
    $activeConnectors | Format-List *
}
Write-Host 'This snapshot does not establish whether the most recent synchronization completed successfully.'
