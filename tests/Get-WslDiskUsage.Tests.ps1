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
            # Default mock: inside probe fails for all distros.
            Mock Get-WslDistroUsedBytes { $null }
        }

        It 'returns one row per distro' {
            (Get-WslDiskUsage -HostOnly).Count | Should -Be 2
        }

        It 'computes VhdxSizeGB' {
            (Get-WslDiskUsage -HostOnly | Where-Object Name -eq 'Ubuntu').VhdxSizeGB | Should -Be 200
        }

        It 'formats Size as a human-readable string' {
            (Get-WslDiskUsage -HostOnly | Where-Object Name -eq 'Ubuntu').Size | Should -Be '200.00 GB'
        }

        It 'tags output with the WslTools.DiskUsage type' {
            (Get-WslDiskUsage -HostOnly | Select-Object -First 1).PSObject.TypeNames |
                Should -Contain 'WslTools.DiskUsage'
        }

        It 'leaves inside fields null when -HostOnly is set' {
            $r = Get-WslDiskUsage -HostOnly | Where-Object Name -eq 'Ubuntu'
            $r.UsedInsideBytes | Should -BeNullOrEmpty
            $r.ReclaimableBytes | Should -BeNullOrEmpty
        }

        It 'does not call Get-WslDistroUsedBytes when -HostOnly is set' {
            Get-WslDiskUsage -HostOnly | Out-Null
            Should -Invoke Get-WslDistroUsedBytes -Times 0
        }

        It 'fills inside fields when the inside probe succeeds (best-effort default)' {
            Mock Get-WslDistroUsedBytes -ParameterFilter { $Distribution -eq 'Ubuntu' } { 100GB }
            $r = Get-WslDiskUsage | Where-Object Name -eq 'Ubuntu'
            $r.UsedInsideBytes | Should -Be 100GB
            $r.ReclaimableBytes | Should -Be 100GB
            $r.Reclaimable | Should -Be '100.00 GB'
        }

        It 'leaves inside fields null when the inside probe returns null (graceful fail)' {
            Mock Get-WslDistroUsedBytes { $null }
            $r = Get-WslDiskUsage | Where-Object Name -eq 'Ubuntu'
            $r.UsedInsideBytes | Should -BeNullOrEmpty
            $r.ReclaimableBytes | Should -BeNullOrEmpty
        }

        It 'filters by -Distribution' {
            $r = Get-WslDiskUsage -HostOnly -Distribution 'Ubuntu'
            @($r).Count | Should -Be 1
            $r.Name | Should -Be 'Ubuntu'
        }

        It 'throws when -Distribution does not match anything' {
            { Get-WslDiskUsage -HostOnly -Distribution 'NoSuchThing' } |
                Should -Throw -ExpectedMessage "*not found*"
        }
    }
}
