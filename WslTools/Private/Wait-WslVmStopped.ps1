function Wait-WslVmStopped {
    [CmdletBinding()]
    param(
        [int]$TimeoutSeconds = 30
    )
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $vm = Get-Process -Name vmmemWSL -ErrorAction SilentlyContinue
        if (-not $vm) { return $true }
        Start-Sleep -Milliseconds 500
    }
    $false
}
