BeforeDiscovery {
    Import-Module (Resolve-Path (Join-Path $PSScriptRoot '..\WslTools\WslTools.psd1')) -Force
}

AfterAll {
    Remove-Module WslTools -ErrorAction SilentlyContinue
}

Describe 'Get-WslDiskUsage' {
    InModuleScope WslTools {
        BeforeEach {
            Mock Get-WslDistro {
                @(
                    [pscustomobject]@{
                        Name = 'Ubuntu'; State = 'Stopped'
                        BasePath = 'C:\u'; VhdxPath = 'C:\u\ext4.vhdx'
                        VhdxSizeBytes = 200GB; Version = 2
                    },
                    [pscustomobject]@{
                        Name = 'Debian'; State = 'Running'
                        BasePath = 'C:\d'; VhdxPath = 'C:\d\ext4.vhdx'
                        VhdxSizeBytes = 10GB; Version = 2
                    }
                )
            }
        }

        It 'returns one row per distro' {
            (Get-WslDiskUsage).Count | Should -Be 2
        }

        It 'computes VhdxSizeGB' {
            (Get-WslDiskUsage | Where-Object Name -eq 'Ubuntu').VhdxSizeGB | Should -Be 200
        }

        It 'leaves UsedInsideBytes null without -IncludeInside' {
            (Get-WslDiskUsage | Where-Object Name -eq 'Ubuntu').UsedInsideBytes | Should -BeNullOrEmpty
        }

        It 'filters by -Distribution' {
            $r = Get-WslDiskUsage -Distribution 'Ubuntu'
            @($r).Count | Should -Be 1
            $r.Name | Should -Be 'Ubuntu'
        }

        It 'throws when -Distribution does not match anything' {
            { Get-WslDiskUsage -Distribution 'NoSuchThing' } | Should -Throw -ExpectedMessage "*not found*"
        }
    }
}
