<#
.SYNOPSIS
Find the distro with the largest reclaimable space and compact it.

.DESCRIPTION
Computes reclaimable space (host vhdx size minus bytes used inside) for each
distro, picks the worst offender, and compacts it. Quit Docker Desktop first
or pass -Force.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$Force,
    [switch]$RunFstrim
)

Import-Module (Join-Path $PSScriptRoot '..\WslTools\WslTools.psd1') -Force

$target = Get-WslDiskUsage -IncludeInside |
    Where-Object { $_.ReclaimableGB -ne $null } |
    Sort-Object ReclaimableGB -Descending |
    Select-Object -First 1

if (-not $target) {
    Write-Warning "No distros with measurable reclaimable space."
    return
}

Write-Host ("Largest reclaimable: {0} ({1} GB reclaimable, vhdx {2} GB)" -f `
    $target.Name, $target.ReclaimableGB, $target.VhdxSizeGB)

if ($PSCmdlet.ShouldProcess($target.Name, 'Optimize-WslVhdx')) {
    Optimize-WslVhdx -Distribution $target.Name -Force:$Force -RunFstrim:$RunFstrim -Verbose
}
