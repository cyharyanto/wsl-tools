function Optimize-WslVhdx {
<#
.SYNOPSIS
Compact a WSL2 distro's ext4.vhdx to reclaim disk space on the Windows host.

.DESCRIPTION
WSL2 vhdx files grow as the distro writes data but never shrink on their own,
even after `fstrim`. This cmdlet:
  1. Pre-flights: detects Docker Desktop (which auto-restarts the WSL VM
     within seconds of `wsl --shutdown`, keeping vhdx handles open) and
     aborts unless -Force.
  2. Optionally runs `sudo fstrim -av` inside the distro (-RunFstrim).
  3. Calls `wsl --shutdown` and waits for vmmemWSL to exit.
  4. Self-elevates (UAC) and runs `diskpart compact vdisk` against the vhdx.

Returns an object with before/after sizes and reclaimed bytes.

.PARAMETER Distribution
Name of the WSL distribution to compact (e.g. 'Ubuntu').

.PARAMETER RunFstrim
Run `sudo fstrim -av` inside the distro before shutting down. Optional.

.PARAMETER Force
Skip the Docker Desktop running check. Use only if you know what you're doing.

.EXAMPLE
Optimize-WslVhdx -Distribution Ubuntu

.EXAMPLE
Optimize-WslVhdx -Distribution Ubuntu -RunFstrim -Verbose
#>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory)]
        [string]$Distribution,

        [switch]$RunFstrim,

        [switch]$Force
    )

    $vhdx = Resolve-WslVhdxPath -Distribution $Distribution
    $sizeBefore = (Get-Item $vhdx).Length

    Write-Verbose "Distribution : $Distribution"
    Write-Verbose "vhdx path    : $vhdx"
    Write-Verbose "size before  : $([math]::Round($sizeBefore/1GB, 2)) GB"

    $docker = Get-Process -Name 'Docker Desktop', 'com.docker.backend' -ErrorAction SilentlyContinue
    if ($docker -and -not $Force) {
        throw "Docker Desktop is running and will auto-restart the WSL VM within seconds of 'wsl --shutdown', keeping the vhdx locked. Quit Docker Desktop fully (or pass -Force)."
    }

    if ($RunFstrim) {
        if ($PSCmdlet.ShouldProcess($Distribution, "wsl -d $Distribution -- sudo fstrim -av")) {
            & wsl.exe -d $Distribution -- sudo fstrim -av
        }
    }

    if (-not $PSCmdlet.ShouldProcess($vhdx, "wsl --shutdown + elevated diskpart compact")) { return }

    & wsl.exe --shutdown
    if (-not (Wait-WslVmStopped -TimeoutSeconds 30)) {
        throw "WSL VM (vmmemWSL) did not exit within 30s. Something is keeping it alive (Docker Desktop?)."
    }

    $scriptPath = Join-Path $env:TEMP "compact-$([guid]::NewGuid()).txt"
    $logPath    = "$scriptPath.log"
    $diskpartScript = @(
        "select vdisk file=`"$vhdx`""
        'attach vdisk readonly'
        'compact vdisk'
        'detach vdisk'
        'exit'
    ) -join "`r`n"
    Set-Content -Path $scriptPath -Value $diskpartScript -Encoding ASCII

    try {
        Start-Process -FilePath 'cmd.exe' `
            -ArgumentList '/c', "diskpart /s `"$scriptPath`" > `"$logPath`" 2>&1" `
            -Verb RunAs -Wait

        $log = if (Test-Path $logPath) { Get-Content $logPath -Raw } else { '' }
        $cleanLog = (($log -replace '\s+\d+ percent completed', '') -replace '(\r?\n){2,}', "`r`n").Trim()
        Write-Verbose "diskpart output:`n$cleanLog"

        if ($cleanLog -notmatch 'successfully compacted') {
            throw "diskpart did not report success. Output:`n$cleanLog"
        }
    } finally {
        Remove-Item $scriptPath, $logPath -ErrorAction SilentlyContinue
    }

    $sizeAfter = (Get-Item $vhdx).Length
    [pscustomobject]@{
        Distribution    = $Distribution
        VhdxPath        = $vhdx
        SizeBeforeBytes = $sizeBefore
        SizeAfterBytes  = $sizeAfter
        SizeBeforeGB    = [math]::Round($sizeBefore / 1GB, 2)
        SizeAfterGB     = [math]::Round($sizeAfter / 1GB, 2)
        ReclaimedGB     = [math]::Round(($sizeBefore - $sizeAfter) / 1GB, 2)
    }
}
