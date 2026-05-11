function Enable-MsStoreAutoUpdate {
<#
.SYNOPSIS
Re-enable Microsoft Store background auto-updates.

.DESCRIPTION
Reverses Disable-MsStoreAutoUpdate:

  1. Removes the HKLM\SOFTWARE\Policies\Microsoft\WindowsStore!AutoDownload
     registry value (returning Store to default behavior).
  2. Re-enables both \Microsoft\Windows\InstallService\ScanForUpdates and
     ScanForUpdatesAsUser scheduled tasks.

Self-elevates via UAC. Returns the resulting state.

.EXAMPLE
Enable-MsStoreAutoUpdate
#>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    param()

    if (-not $PSCmdlet.ShouldProcess('Microsoft Store', 'Enable auto-updates (remove policy + enable scan tasks)')) { return }

    $cmd = @'
$ErrorActionPreference = 'Continue'
$path = 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore'
if (Test-Path $path) {
    Remove-ItemProperty -Path $path -Name 'AutoDownload' -ErrorAction SilentlyContinue
}
Enable-ScheduledTask -TaskPath '\Microsoft\Windows\InstallService\' -TaskName 'ScanForUpdates' | Out-Null
Enable-ScheduledTask -TaskPath '\Microsoft\Windows\InstallService\' -TaskName 'ScanForUpdatesAsUser' | Out-Null
'@

    try {
        Start-Process powershell.exe `
            -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-Command',$cmd `
            -Verb RunAs -Wait -ErrorAction Stop
    } catch {
        throw "Elevation declined or failed: $($_.Exception.Message)"
    }

    Get-MsStoreAutoUpdate
}
