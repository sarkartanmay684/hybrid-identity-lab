#Requires -Version 5.1
<#
.SYNOPSIS
Requests one delta synchronization cycle on the active Entra Connect server.
.DESCRIPTION
Checks the ADSync service, scheduler and current connector activity first.
Respects disabled/suspended scheduling and staging mode. A delta cycle can
export pending changes, including deletions. It is not a single-user sync.
Supports -WhatIf. Request acceptance does not prove cycle completion.
.EXAMPLE
.\scripts\Start-DeltaSync.ps1 -WhatIf
.EXAMPLE
.\scripts\Start-DeltaSync.ps1
.NOTES
Use 64-bit Windows PowerShell 5.1 on the Entra Connect Sync server.
Validate in your lab before marking this script as tested.
.LINK
https://learn.microsoft.com/en-us/entra/identity/hybrid/connect/how-to-connect-sync-feature-scheduler
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param()

$ErrorActionPreference = 'Stop'

if ($PSVersionTable.PSEdition -ne 'Desktop' -or -not [Environment]::Is64BitProcess) {
    throw 'Use 64-bit Windows PowerShell 5.1 on the Entra Connect Sync server.'
}

Import-Module ADSync -ErrorAction Stop
$syncService = Get-Service -Name ADSync -ErrorAction Stop
if ($syncService.Status -ne 'Running') {
    throw "The ADSync service is $($syncService.Status). No cycle was requested."
}

$scheduler = Get-ADSyncScheduler -ErrorAction Stop
foreach ($propertyName in @('SyncCycleInProgress', 'SyncCycleEnabled', 'SchedulerSuspended', 'StagingModeEnabled')) {
    if ($null -eq $scheduler.PSObject.Properties[$propertyName]) {
        throw "Scheduler property '$propertyName' was unavailable. No cycle was requested."
    }
}
$activeConnectors = @(Get-ADSyncConnectorRunStatus -ErrorAction Stop)

if ($scheduler.SyncCycleInProgress -or $activeConnectors.Count -gt 0) {
    Write-Warning 'A cycle or connector is already running. No additional cycle was requested.'
    return
}
if ($scheduler.SchedulerSuspended) {
    throw 'Connect has suspended scheduling. Finish any open configuration or upgrade first.'
}
if ($scheduler.SyncCycleEnabled -ne $true) {
    throw 'SyncCycleEnabled is False. This script respects that pause. Review the reason before deliberately resuming scheduled synchronization.'
}
if ($scheduler.StagingModeEnabled) {
    throw 'This server is in staging mode. This script is intended for the active sync server.'
}

if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Request a delta cycle that can export all pending changes')) {
    Write-Host ('Request time (UTC): {0}' -f (Get-Date).ToUniversalTime().ToString('o'))
    $requestResult = Start-ADSyncSyncCycle -PolicyType Delta -ErrorAction Stop
    $requestResult

    if ($null -ne $requestResult -and [string]$requestResult.Result -eq 'Success') {
        Write-Host 'Request accepted. Check Operations in Synchronization Service Manager for the completed run and any errors.'
    }
    else {
        Write-Warning 'The response did not confirm acceptance. Inspect the returned result and current run status before retrying.'
    }
}
