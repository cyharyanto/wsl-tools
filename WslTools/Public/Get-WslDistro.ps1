function Get-WslDistro {
<#
.SYNOPSIS
List installed WSL distributions with their state and vhdx paths.

.DESCRIPTION
Reads HKCU\Software\Microsoft\Windows\CurrentVersion\Lxss to enumerate distros,
then queries `wsl --list --running` to determine which are currently running.
Returns one PSCustomObject per distro with Name, Version, State, BasePath,
VhdxPath, VhdxSizeBytes, and Size (human-readable string).

.EXAMPLE
Get-WslDistro

.EXAMPLE
Get-WslDistro | Where-Object State -eq 'Running'
#>
    [CmdletBinding()]
    param()

    $lxss = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'
    if (-not (Test-Path $lxss)) {
        Write-Warning "WSL registry root not found at $lxss. Is WSL installed?"
        return
    }

    $running = @{}
    $prevUtf8 = $env:WSL_UTF8
    $env:WSL_UTF8 = '1'
    try {
        $raw = & wsl.exe --list --running --quiet 2>$null
        if ($LASTEXITCODE -eq 0 -and $raw) {
            foreach ($line in $raw) {
                $name = ($line -replace "`0", '').Trim()
                if ($name) { $running[$name] = $true }
            }
        }
    } catch {
        Write-Verbose "wsl --list --running failed: $_"
    } finally {
        if ($null -eq $prevUtf8) { Remove-Item Env:WSL_UTF8 -ErrorAction SilentlyContinue }
        else { $env:WSL_UTF8 = $prevUtf8 }
    }

    Get-ChildItem $lxss -ErrorAction SilentlyContinue | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
        if (-not $p -or -not $p.DistributionName) { return }

        $base = $p.BasePath -replace '^\\\\\?\\', ''
        $vhdx = Join-Path $base 'ext4.vhdx'
        $vhdxExists = Test-Path $vhdx
        $vhdxSize = if ($vhdxExists) { (Get-Item $vhdx).Length } else { $null }

        $obj = [pscustomobject]@{
            Name          = $p.DistributionName
            Version       = $p.Version
            State         = if ($running.ContainsKey($p.DistributionName)) { 'Running' } else { 'Stopped' }
            BasePath      = $base
            VhdxPath      = if ($vhdxExists) { $vhdx } else { $null }
            VhdxSizeBytes = $vhdxSize
            Size          = Format-WslSize -Bytes $vhdxSize
        }
        $obj.PSObject.TypeNames.Insert(0, 'WslTools.Distro')
        $obj
    }
}
