BeforeDiscovery {
    Import-Module (Resolve-Path (Join-Path $PSScriptRoot '..\WslTools\WslTools.psd1')) -Force
}

AfterAll {
    Remove-Module WslTools -ErrorAction SilentlyContinue
}

Describe 'Resolve-WslVhdxPath' {
    InModuleScope WslTools {
        It 'returns the vhdx path when the distro exists' {
            Mock Test-Path { $true }
            Mock Get-ChildItem -ParameterFilter { $Path -like '*Lxss*' } {
                @(
                    [pscustomobject]@{ PSPath = 'fakekey1' }
                    [pscustomobject]@{ PSPath = 'fakekey2' }
                )
            }
            Mock Get-ItemProperty -ParameterFilter { $Path -eq 'fakekey1' } {
                [pscustomobject]@{ DistributionName = 'Other'; BasePath = 'C:\nope' }
            }
            Mock Get-ItemProperty -ParameterFilter { $Path -eq 'fakekey2' } {
                [pscustomobject]@{ DistributionName = 'Ubuntu'; BasePath = 'C:\real\base' }
            }

            Resolve-WslVhdxPath -Distribution 'Ubuntu' | Should -Be 'C:\real\base\ext4.vhdx'
        }

        It 'strips the \\?\ prefix from BasePath' {
            Mock Test-Path { $true }
            Mock Get-ChildItem -ParameterFilter { $Path -like '*Lxss*' } {
                @([pscustomobject]@{ PSPath = 'k' })
            }
            Mock Get-ItemProperty {
                [pscustomobject]@{ DistributionName = 'Debian'; BasePath = '\\?\C:\wsl\debian' }
            }

            Resolve-WslVhdxPath -Distribution 'Debian' | Should -Be 'C:\wsl\debian\ext4.vhdx'
        }

        It 'throws when the distro is not found' {
            Mock Test-Path { $true }
            Mock Get-ChildItem -ParameterFilter { $Path -like '*Lxss*' } {
                @([pscustomobject]@{ PSPath = 'k' })
            }
            Mock Get-ItemProperty {
                [pscustomobject]@{ DistributionName = 'Other'; BasePath = 'C:\x' }
            }

            { Resolve-WslVhdxPath -Distribution 'Missing' } | Should -Throw -ExpectedMessage "*not found*"
        }

        It 'throws when the WSL registry root is missing' {
            Mock Test-Path -ParameterFilter { $Path -like '*Lxss*' } { $false }

            { Resolve-WslVhdxPath -Distribution 'Anything' } | Should -Throw -ExpectedMessage "*WSL registry root not found*"
        }

        It 'throws when the vhdx file does not exist on disk' {
            Mock Test-Path -ParameterFilter { $Path -like '*Lxss*' } { $true }
            Mock Test-Path -ParameterFilter { $Path -like '*ext4.vhdx*' } { $false }
            Mock Get-ChildItem -ParameterFilter { $Path -like '*Lxss*' } {
                @([pscustomobject]@{ PSPath = 'k' })
            }
            Mock Get-ItemProperty {
                [pscustomobject]@{ DistributionName = 'Ghost'; BasePath = 'C:\gone' }
            }

            { Resolve-WslVhdxPath -Distribution 'Ghost' } | Should -Throw -ExpectedMessage "*vhdx not found*"
        }
    }
}
