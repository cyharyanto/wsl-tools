BeforeDiscovery {
    Import-Module (Resolve-Path (Join-Path $PSScriptRoot '..\WslTools\WslTools.psd1')) -Force
}

AfterAll {
    Remove-Module WslTools -ErrorAction SilentlyContinue
}

Describe 'Format-WslSize' {
    InModuleScope WslTools {
        It 'returns empty string for $null' {
            Format-WslSize -Bytes $null | Should -Be ''
        }

        It 'formats bytes under 1KB as B' {
            Format-WslSize -Bytes 0    | Should -Be '0 B'
            Format-WslSize -Bytes 512  | Should -Be '512 B'
            Format-WslSize -Bytes 1023 | Should -Be '1023 B'
        }

        It 'formats KB' {
            Format-WslSize -Bytes 1KB        | Should -Be '1.00 KB'
            Format-WslSize -Bytes (1.5 * 1KB) | Should -Be '1.50 KB'
        }

        It 'formats MB' {
            Format-WslSize -Bytes 117440512 | Should -Be '112.00 MB'
        }

        It 'formats GB' {
            Format-WslSize -Bytes 12235833344  | Should -Be '11.40 GB'
            Format-WslSize -Bytes 148789788672 | Should -Be '138.57 GB'
        }

        It 'formats TB' {
            Format-WslSize -Bytes 2TB | Should -Be '2.00 TB'
        }
    }
}
