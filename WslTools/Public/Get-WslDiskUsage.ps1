function Get-WslDiskUsage {
<#
.SYNOPSIS
Report disk usage for WSL distros: vhdx size on host, plus a best-effort
reclaimable estimate from inside each distro.

.DESCRIPTION
For each distro (or one named via -Distribution), returns:
  - VhdxSizeBytes / Size : the vhdx file size on the Windows host
  - UsedInsideBytes / UsedInside : bytes actually used inside the distro
  - ReclaimableBytes / Reclaimable : (vhdx size) - (used inside)

By default the inside check is attempted for every distro on a best-effort
basis; failures (distro can't start, df can't run, etc.) leave the inside
fields null and continue. Use -HostOnly to skip the inside check entirely
(faster, no distros are started).

.PARAMETER Distribution
Limit output to one distro by name.

.PARAMETER HostOnly
Skip the inside-distro df probe. Returns vhdx size on host only; faster and
will not start any stopped distros.

.EXAMPLE
Get-WslDiskUsage

.EXAMPLE
Get-WslDiskUsage -HostOnly

.EXAMPLE
Get-WslDiskUsage | Sort-Object ReclaimableBytes -Descending
#>
    [CmdletBinding()]
    param(
        [string]$Distribution,
        [switch]$HostOnly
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
            Size             = Format-WslSize -Bytes $d.VhdxSizeBytes
            UsedInsideBytes  = $null
            UsedInsideGB     = $null
            UsedInside       = ''
            ReclaimableBytes = $null
            ReclaimableGB    = $null
            Reclaimable      = ''
        }

        if (-not $HostOnly -and $d.VhdxPath) {
            $usedBytes = Get-WslDistroUsedBytes -Distribution $d.Name
            if ($null -ne $usedBytes) {
                $reclaim = $d.VhdxSizeBytes - $usedBytes
                $row.UsedInsideBytes  = $usedBytes
                $row.UsedInsideGB     = [math]::Round($usedBytes / 1GB, 2)
                $row.UsedInside       = Format-WslSize -Bytes $usedBytes
                $row.ReclaimableBytes = $reclaim
                $row.ReclaimableGB    = [math]::Round($reclaim / 1GB, 2)
                $row.Reclaimable      = Format-WslSize -Bytes $reclaim
            }
        }

        $obj = [pscustomobject]$row
        $obj.PSObject.TypeNames.Insert(0, 'WslTools.DiskUsage')
        $obj
    }
}
