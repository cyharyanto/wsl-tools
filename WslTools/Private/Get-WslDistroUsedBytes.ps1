function Get-WslDistroUsedBytes {
<#
.SYNOPSIS
Best-effort: return bytes used inside a WSL distro by running df, or $null on failure.
#>
    [CmdletBinding()]
    [OutputType([Nullable[int64]])]
    param(
        [Parameter(Mandatory)]
        [string]$Distribution
    )

    $prevUtf8 = $env:WSL_UTF8
    $env:WSL_UTF8 = '1'
    try {
        $df = & wsl.exe -d $Distribution -- df -B1 / 2>$null
        if ($LASTEXITCODE -ne 0 -or -not $df) {
            Write-Verbose "df failed for '$Distribution' (exit $LASTEXITCODE); inside data unavailable."
            return $null
        }
        $line = ($df | Select-Object -Last 1)
        if ($line -match '^\S+\s+(\d+)\s+(\d+)\s+(\d+)') {
            return [int64]$Matches[2]
        }
        Write-Verbose "Could not parse df output for '$Distribution': $line"
        return $null
    } catch {
        Write-Verbose "Exception running df for '$Distribution': $_"
        return $null
    } finally {
        if ($null -eq $prevUtf8) { Remove-Item Env:WSL_UTF8 -ErrorAction SilentlyContinue }
        else { $env:WSL_UTF8 = $prevUtf8 }
    }
}
