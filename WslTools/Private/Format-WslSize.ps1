function Format-WslSize {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(ValueFromPipeline)]
        [Nullable[int64]]$Bytes
    )
    process {
        if ($null -eq $Bytes) { return '' }
        if ($Bytes -lt 1KB) { return ('{0} B' -f $Bytes) }
        $units = 'KB', 'MB', 'GB', 'TB', 'PB'
        $n = [double]$Bytes / 1KB
        $i = 0
        while ($n -ge 1024 -and $i -lt $units.Length - 1) { $n /= 1024; $i++ }
        '{0:N2} {1}' -f $n, $units[$i]
    }
}
