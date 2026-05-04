BeforeAll {
    Import-Module (Resolve-Path (Join-Path $PSScriptRoot '..\WslTools\WslTools.psd1')) -Force
}

AfterAll {
    Remove-Module WslTools -ErrorAction SilentlyContinue
}

Describe 'Integration: real WSL state' -Tag 'Integration' {
    It 'Get-WslDistro lists at least one distro' {
        $distros = Get-WslDistro
        $distros | Should -Not -BeNullOrEmpty
        @($distros).Count | Should -BeGreaterThan 0
    }

    It 'every distro has a non-empty Name' {
        Get-WslDistro | ForEach-Object {
            $_.Name | Should -Not -BeNullOrEmpty
        }
    }

    It 'Get-WslDiskUsage reports a positive vhdx size for each distro that has a vhdx' {
        Get-WslDiskUsage | Where-Object VhdxPath | ForEach-Object {
            $_.VhdxSizeBytes | Should -BeGreaterThan 0
        }
    }
}
