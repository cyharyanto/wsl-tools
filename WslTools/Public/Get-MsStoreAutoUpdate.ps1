function Get-MsStoreAutoUpdate {
<#
.SYNOPSIS
Report whether Microsoft Store auto-updates are currently disabled.

.DESCRIPTION
Inspects the two layers that gate Microsoft Store background auto-updates and
returns a single status object. Both layers are read-only here, so no admin is
required:

  1. Registry policy: HKLM\SOFTWARE\Policies\Microsoft\WindowsStore!AutoDownload
     Values: 2 = off (notify only); 4 = on (auto-download+install);
     absent = default (on).
  2. Scheduled tasks driving the background scan:
       \Microsoft\Windows\InstallService\ScanForUpdates
       \Microsoft\Windows\InstallService\ScanForUpdatesAsUser

Effective is "Disabled" only when both layers are off.

.EXAMPLE
Get-MsStoreAutoUpdate
#>
    [CmdletBinding()]
    param()

    $policyPath  = 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore'
    $autoDownload = $null
    if (Test-Path $policyPath) {
        $autoDownload = (Get-ItemProperty $policyPath -Name AutoDownload -ErrorAction SilentlyContinue).AutoDownload
    }

    $policyState = if ($null -eq $autoDownload) { 'Default (Enabled)' }
                   elseif ($autoDownload -eq 2)  { 'Disabled' }
                   elseif ($autoDownload -eq 4)  { 'Enabled' }
                   else                          { "Unknown ($autoDownload)" }

    $taskStates = @{}
    foreach ($name in 'ScanForUpdates','ScanForUpdatesAsUser') {
        $t = Get-ScheduledTask -TaskPath '\Microsoft\Windows\InstallService\' -TaskName $name -ErrorAction SilentlyContinue
        $taskStates[$name] = if ($t) { $t.State.ToString() } else { 'NotFound' }
    }

    $policyDisabled = $autoDownload -eq 2
    $tasksDisabled  = ($taskStates['ScanForUpdates'] -eq 'Disabled') -and ($taskStates['ScanForUpdatesAsUser'] -eq 'Disabled')

    $effective = if ($policyDisabled -and $tasksDisabled) { 'Disabled' }
                 elseif ($policyDisabled -or $tasksDisabled) { 'PartiallyDisabled' }
                 else { 'Enabled' }

    [pscustomobject]@{
        Effective            = $effective
        AutoDownloadPolicy   = $policyState
        AutoDownloadValue    = $autoDownload
        ScanForUpdates       = $taskStates['ScanForUpdates']
        ScanForUpdatesAsUser = $taskStates['ScanForUpdatesAsUser']
    }
}
