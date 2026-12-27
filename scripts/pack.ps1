function Write-KcdPak {
    param(
        [Parameter(Mandatory)][string]$Destination,
        [Parameter(Mandatory)][string]$StageFolder,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Entries
    )
    $encoding = [Text.UTF8Encoding]::new($false)
    foreach ($path in $Entries.Keys) {
        $target = Join-Path $StageFolder $path
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
        if ($Entries[$path] -is [byte[]]) {
            [IO.File]::WriteAllBytes($target, $Entries[$path])
        } else {
            [IO.File]::WriteAllText($target, $Entries[$path], $encoding)
        }
    }

    Invoke-KcrPython pack_pak (@($Destination, $StageFolder) + @($Entries.Keys))

    $pak = [IO.Compression.ZipFile]::OpenRead($Destination)
    try {
        if ($pak.Entries.Count -ne $Entries.Count) { throw "Wrong member count in $Destination." }
        foreach ($path in $Entries.Keys) {
            $entry = $pak.GetEntry($path)
            if (-not $entry) { throw "Missing member: $path" }
            if ($path.EndsWith('.xml')) {
                [void](Read-XmlFromArchive $pak $path)
            }
        }
    } finally {
        $pak.Dispose()
    }
}
