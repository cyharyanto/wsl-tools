BeforeDiscovery {
    Import-Module (Resolve-Path (Join-Path $PSScriptRoot '..\WslTools\WslTools.psd1')) -Force
}

AfterAll {
    Remove-Module WslTools -ErrorAction SilentlyContinue
}

Describe 'Get-MsStoreAutoUpdate' {
    InModuleScope WslTools {
        Context 'when fully disabled (both layers)' {
            BeforeEach {
                Mock Test-Path { $true } -ParameterFilter { $Path -eq 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' }
                Mock Get-ItemProperty { [pscustomobject]@{ AutoDownload = 2 } } -ParameterFilter { $Path -eq 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' }
                Mock Get-ScheduledTask {
                    [pscustomobject]@{ TaskName = $TaskName; State = 'Disabled' }
                }
            }
            It 'reports Effective=Disabled' {
                (Get-MsStoreAutoUpdate).Effective | Should -Be 'Disabled'
            }
            It 'reports policy as Disabled with value 2' {
                $r = Get-MsStoreAutoUpdate
                $r.AutoDownloadPolicy | Should -Be 'Disabled'
                $r.AutoDownloadValue | Should -Be 2
            }
            It 'reports both tasks as Disabled' {
                $r = Get-MsStoreAutoUpdate
                $r.ScanForUpdates | Should -Be 'Disabled'
                $r.ScanForUpdatesAsUser | Should -Be 'Disabled'
            }
        }

        Context 'when default (no policy, tasks Ready)' {
            BeforeEach {
                Mock Test-Path { $false } -ParameterFilter { $Path -eq 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' }
                Mock Get-ScheduledTask {
                    [pscustomobject]@{ TaskName = $TaskName; State = 'Ready' }
                }
            }
            It 'reports Effective=Enabled' {
                (Get-MsStoreAutoUpdate).Effective | Should -Be 'Enabled'
            }
            It 'reports policy as Default' {
                (Get-MsStoreAutoUpdate).AutoDownloadPolicy | Should -Be 'Default (Enabled)'
            }
            It 'leaves AutoDownloadValue null' {
                (Get-MsStoreAutoUpdate).AutoDownloadValue | Should -BeNullOrEmpty
            }
        }

        Context 'when only policy applied but tasks still Ready' {
            BeforeEach {
                Mock Test-Path { $true } -ParameterFilter { $Path -eq 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' }
                Mock Get-ItemProperty { [pscustomobject]@{ AutoDownload = 2 } } -ParameterFilter { $Path -eq 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' }
                Mock Get-ScheduledTask {
                    [pscustomobject]@{ TaskName = $TaskName; State = 'Ready' }
                }
            }
            It 'reports Effective=PartiallyDisabled' {
                (Get-MsStoreAutoUpdate).Effective | Should -Be 'PartiallyDisabled'
            }
        }

        Context 'when only tasks disabled but no policy' {
            BeforeEach {
                Mock Test-Path { $false } -ParameterFilter { $Path -eq 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' }
                Mock Get-ScheduledTask {
                    [pscustomobject]@{ TaskName = $TaskName; State = 'Disabled' }
                }
            }
            It 'reports Effective=PartiallyDisabled' {
                (Get-MsStoreAutoUpdate).Effective | Should -Be 'PartiallyDisabled'
            }
        }

        Context 'when AutoDownload has an unexpected value' {
            BeforeEach {
                Mock Test-Path { $true } -ParameterFilter { $Path -eq 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' }
                Mock Get-ItemProperty { [pscustomobject]@{ AutoDownload = 99 } } -ParameterFilter { $Path -eq 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' }
                Mock Get-ScheduledTask {
                    [pscustomobject]@{ TaskName = $TaskName; State = 'Ready' }
                }
            }
            It 'reports the policy as Unknown with the raw value' {
                (Get-MsStoreAutoUpdate).AutoDownloadPolicy | Should -Be 'Unknown (99)'
            }
        }
    }
}
