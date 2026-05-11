function Disable-MsStoreAutoUpdate {
<#
.SYNOPSIS
Disable Microsoft Store background auto-updates (policy + scan tasks).

.DESCRIPTION
On Windows 11 build 26200+, the Microsoft Store UI only offers Pause 1-5 weeks;
the permanent "App updates" toggle was removed. This cmdlet applies the two
layers underneath that still work:

  1. Sets HKLM\SOFTWARE\Policies\Microsoft\WindowsStore!AutoDownload = 2.
     Store may notify, but cannot auto-install.
  2. Disables both \Microsoft\Windows\InstallService\ScanForUpdates and
     ScanForUpdatesAsUser scheduled tasks. Store does not even scan in the
     background.

Manual updates via Store -> Library -> Get updates still work: that path starts
InstallService on demand and applies updates the user explicitly chooses.

Reversible with Enable-MsStoreAutoUpdate.

Self-elevates via UAC. Returns the resulting state.

Why this lives in WslTools: WSL is delivered as a Store Appx package, and its
background auto-upgrade can fail (Error 1922, WSLService could not be deleted)
when Docker Desktop or running distros hold C:\Program Files\WSL\* binaries
open. Disabling auto-update lets the user run WSL upgrades manually at a safe
moment (e.g. right after a Windows reboot, before launching Docker).

.EXAMPLE
Disable-MsStoreAutoUpdate

.EXAMPLE
Disable-MsStoreAutoUpdate -Verbose
#>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    param()

    if (-not $PSCmdlet.ShouldProcess('Microsoft Store', 'Disable auto-updates (policy + scan tasks)')) { return }

    $cmd = @'
$ErrorActionPreference = 'Stop'
New-Item -Path 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' -Force | Out-Null
Set-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' -Name 'AutoDownload' -Type DWord -Value 2
Disable-ScheduledTask -TaskPath '\Microsoft\Windows\InstallService\' -TaskName 'ScanForUpdates' | Out-Null
Disable-ScheduledTask -TaskPath '\Microsoft\Windows\InstallService\' -TaskName 'ScanForUpdatesAsUser' | Out-Null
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
