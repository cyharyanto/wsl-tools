<#
.SYNOPSIS
Print a disk usage report for all WSL distros.

.DESCRIPTION
Imports the WslTools module and emits a sorted table of vhdx sizes.
With -IncludeInside, also reports bytes used inside each distro and a
reclaimable estimate (will start stopped distros briefly).
#>
[CmdletBinding()]
param(
    [switch]$IncludeInside
)

Import-Module (Join-Path $PSScriptRoot '..\WslTools\WslTools.psd1') -Force

$rows = Get-WslDiskUsage -IncludeInside:$IncludeInside | Sort-Object VhdxSizeBytes -Descending

if ($IncludeInside) {
    $rows | Format-Table Name, State, VhdxSizeGB, UsedInsideGB, ReclaimableGB, VhdxPath -AutoSize
} else {
    $rows | Format-Table Name, State, VhdxSizeGB, VhdxPath -AutoSize
}
