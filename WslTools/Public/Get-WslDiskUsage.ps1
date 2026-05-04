function Get-WslDiskUsage {
<#
.SYNOPSIS
Report disk usage for WSL distros: vhdx size on host, optionally bytes used inside.

.DESCRIPTION
For each distro (or one named via -Distribution), returns vhdx size on the
Windows host. With -IncludeInside, also runs `df -B1 /` inside the distro to
report bytes actually used and a reclaimable estimate (host_size - used_inside).
The -IncludeInside switch will start stopped distros briefly.

.PARAMETER Distribution
Limit output to one distro by name.

.PARAMETER IncludeInside
Also report bytes used inside each distro (requires running the distro).

.EXAMPLE
Get-WslDiskUsage | Format-Table

.EXAMPLE
Get-WslDiskUsage -IncludeInside | Sort-Object ReclaimableGB -Descending
#>
    [CmdletBinding()]
    param(
        [string]$Distribution,
        [switch]$IncludeInside
    )

    $distros = Get-WslDistro
    if ($Distribution) {
        $distros = $distros | Where-Object { $_.Name -eq $Distribution }
        if (-not $distros) { throw "Distribution '$Distribution' not found." }
    }

    foreach ($d in $distros) {
        $row = [ordered]@{
            Name             = $d.Name
            State            = $d.State
            VhdxPath         = $d.VhdxPath
            VhdxSizeBytes    = $d.VhdxSizeBytes
            VhdxSizeGB       = if ($d.VhdxSizeBytes) { [math]::Round($d.VhdxSizeBytes / 1GB, 2) } else { $null }
            UsedInsideBytes  = $null
            UsedInsideGB     = $null
            ReclaimableGB    = $null
        }

        if ($IncludeInside -and $d.VhdxPath) {
            $prevUtf8 = $env:WSL_UTF8
            $env:WSL_UTF8 = '1'
            try {
                $df = & wsl.exe -d $d.Name -- df -B1 / 2>$null
                if ($LASTEXITCODE -eq 0 -and $df) {
                    $line = $df | Select-Object -Last 1
                    if ($line -match '^\S+\s+(\d+)\s+(\d+)\s+(\d+)') {
                        $usedBytes = [int64]$Matches[2]
                        $row.UsedInsideBytes = $usedBytes
                        $row.UsedInsideGB    = [math]::Round($usedBytes / 1GB, 2)
                        $row.ReclaimableGB   = [math]::Round(($d.VhdxSizeBytes - $usedBytes) / 1GB, 2)
                    }
                } else {
                    Write-Warning "Could not read df from $($d.Name) (exit $LASTEXITCODE)."
                }
            } finally {
                if ($null -eq $prevUtf8) { Remove-Item Env:WSL_UTF8 -ErrorAction SilentlyContinue }
                else { $env:WSL_UTF8 = $prevUtf8 }
            }
        }

        [pscustomobject]$row
    }
}
