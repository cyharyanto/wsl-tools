$exported = @()
foreach ($folder in 'Private', 'Public') {
    $dir = Join-Path $PSScriptRoot $folder
    if (-not (Test-Path $dir)) { continue }
    Get-ChildItem -Path $dir -Filter *.ps1 | ForEach-Object {
        . $_.FullName
        if ($folder -eq 'Public') { $exported += $_.BaseName }
    }
}
Export-ModuleMember -Function $exported
