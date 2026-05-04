<#
.SYNOPSIS
Print a disk usage report for all WSL distros, sorted by host vhdx size.

.DESCRIPTION
Imports the WslTools module and emits the default-formatted table from
Get-WslDiskUsage. By default this attempts a best-effort inside-distro
probe to estimate reclaimable space. Use -HostOnly to skip the inside
probe (faster; will not start any stopped distros).
#>
[CmdletBinding()]
param(
    [switch]$HostOnly
)

Import-Module (Join-Path $PSScriptRoot '..\WslTools\WslTools.psd1') -Force

Get-WslDiskUsage -HostOnly:$HostOnly | Sort-Object VhdxSizeBytes -Descending
