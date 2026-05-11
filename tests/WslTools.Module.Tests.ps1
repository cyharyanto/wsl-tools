BeforeAll {
    $script:ManifestPath = Resolve-Path (Join-Path $PSScriptRoot '..\WslTools\WslTools.psd1')
    Import-Module $script:ManifestPath -Force
}

AfterAll {
    Remove-Module WslTools -ErrorAction SilentlyContinue
}

Describe 'WslTools module' {
    It 'has a valid manifest' {
        Test-ModuleManifest $script:ManifestPath | Should -Not -BeNullOrEmpty
    }

    It 'exports the expected public cmdlets' {
        $exported = (Get-Module WslTools).ExportedFunctions.Keys | Sort-Object
        $exported | Should -Be @(
            'Disable-MsStoreAutoUpdate',
            'Enable-MsStoreAutoUpdate',
            'Get-MsStoreAutoUpdate',
            'Get-WslDiskUsage',
            'Get-WslDistro',
            'Optimize-WslVhdx'
        )
    }

    It 'does not export private helpers' {
        $exported = (Get-Module WslTools).ExportedFunctions.Keys
        $exported | Should -Not -Contain 'Resolve-WslVhdxPath'
        $exported | Should -Not -Contain 'Wait-WslVmStopped'
    }
}
