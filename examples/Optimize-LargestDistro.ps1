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

$target = Get-WslDiskUsage |
    Where-Object { $null -ne $_.ReclaimableBytes } |
    Sort-Object ReclaimableBytes -Descending |
    Select-Object -First 1

if (-not $target) {
    Write-Warning "No distros with measurable reclaimable space."
    return
}

Write-Host ("Largest reclaimable: {0} ({1} reclaimable, vhdx {2})" -f `
    $target.Name, $target.Reclaimable, $target.Size)

if ($PSCmdlet.ShouldProcess($target.Name, 'Optimize-WslVhdx')) {
    Optimize-WslVhdx -Distribution $target.Name -Force:$Force -RunFstrim:$RunFstrim -Verbose
}
