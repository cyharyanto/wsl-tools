@{
    RootModule        = 'WslTools.psm1'
    ModuleVersion     = '0.2.0'
    GUID              = '221b9f01-8694-4546-91eb-78bc9f7c1290'
    Author            = 'Christoforus Yoga Haryanto'
    CompanyName       = 'Christoforus Yoga Haryanto'
    Copyright         = '(c) 2026 Christoforus Yoga Haryanto. MIT License.'
    Description       = 'Inspect and maintain WSL2 distros from the Windows host: list, report disk usage, compact ext4.vhdx, and gate Microsoft Store auto-updates that can break in-use WSL upgrades.'
    PowerShellVersion = '5.1'
    FormatsToProcess  = @('WslTools.Format.ps1xml')
    FunctionsToExport = @(
        'Get-WslDistro',
        'Get-WslDiskUsage',
        'Optimize-WslVhdx',
        'Get-MsStoreAutoUpdate',
        'Disable-MsStoreAutoUpdate',
        'Enable-MsStoreAutoUpdate'
    )
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData       = @{
        PSData = @{
            Tags       = @('WSL', 'WSL2', 'Windows', 'vhdx', 'diskpart', 'Microsoft-Store', 'auto-update')
            LicenseUri = 'https://github.com/cyharyanto/wsl-tools/blob/main/LICENSE'
            ProjectUri = 'https://github.com/cyharyanto/wsl-tools'
        }
    }
}
