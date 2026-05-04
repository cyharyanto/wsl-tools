function Resolve-WslVhdxPath {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Distribution
    )

    $lxss = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'
    if (-not (Test-Path $lxss)) {
        throw "WSL registry root not found: $lxss"
    }

    $entry = Get-ChildItem $lxss -ErrorAction SilentlyContinue |
        ForEach-Object { Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue } |
        Where-Object { $_.DistributionName -eq $Distribution } |
        Select-Object -First 1

    if (-not $entry) {
        $available = Get-ChildItem $lxss -ErrorAction SilentlyContinue |
            ForEach-Object { (Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).DistributionName } |
            Where-Object { $_ }
        throw "Distribution '$Distribution' not found. Available: $($available -join ', ')"
    }

    $base = $entry.BasePath -replace '^\\\\\?\\', ''
    $vhdx = Join-Path $base 'ext4.vhdx'
    if (-not (Test-Path $vhdx)) {
        throw "vhdx not found at expected path: $vhdx"
    }
    $vhdx
}
