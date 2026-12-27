# Both languages must define the same keys in the same order.

function Read-KcrLocalization {
    param(
        [Parameter(Mandatory)][string]$GamePath,
        [Parameter(Mandatory)][string]$SourceDir,
        [Parameter(Mandatory)][string[]]$Languages,
        [string[]]$NewKeys = @()
    )
    $texts = @{}
    $firstLanguage = $Languages[0]
    $expectedKeys = $null
    foreach ($language in $Languages) {
        $text = Get-Content -LiteralPath (Join-Path $SourceDir "$language.xml") -Raw -Encoding UTF8
        $rows = ([xml]$text).SelectNodes('/Table/Row')
        $keys = [Collections.Generic.List[string]]::new()
        $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)

        $archive = Get-GameArchive (Join-Path $GamePath "Localization/${language}_xml.pak")
        try {
            $vanillaKeys = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
            foreach ($file in 'text_ui_soul.xml', 'text_ui_items.xml') {
                $vanilla = Read-XmlFromArchive $archive $file
                foreach ($cell in $vanilla.SelectNodes('/Table/Row/Cell[1]')) {
                    [void]$vanillaKeys.Add($cell.InnerText)
                }
            }
            foreach ($row in $rows) {
                $cells = $row.SelectNodes('Cell')
                if ($cells.Count -ne 3 -or [string]::IsNullOrWhiteSpace($cells[2].InnerText)) {
                    throw "Malformed localization row in $language."
                }
                $key = $cells[0].InnerText
                $known = $vanillaKeys.Contains($key) -or ($NewKeys -ccontains $key)
                if (-not $known -or -not $seen.Add($key)) {
                    throw "Unknown or duplicate localization ID in ${language}: $key"
                }
                [void]$keys.Add($key)
            }
        } finally {
            $archive.Dispose()
        }
        if ($keys.Count -eq 0) { throw "No localization keys found for $language." }
        if ($null -eq $expectedKeys) {
            $expectedKeys = $keys
        } elseif (($keys -join '|') -cne ($expectedKeys -join '|')) {
            throw "Localization IDs must match across languages ($firstLanguage vs $language)."
        }
        $texts[$language] = $text
    }

    return [pscustomobject]@{ Texts = $texts; Keys = $expectedKeys }
}
