# Build the release from an installed Steam copy of Kingdom Come: Deliverance II.

[CmdletBinding()]
param(
    [string]$GamePath = 'C:\Program Files (x86)\Steam\steamapps\common\KingdomComeDeliverance2',
    [string]$PythonPath
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Invoke-KcrPython {
    param([string]$ScriptName, [string[]]$Arguments)
    $scriptFile = Join-Path $PSScriptRoot "scripts\$ScriptName.py"
    & $PythonPath -B -X utf8 $scriptFile @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$ScriptName.py failed (exit $LASTEXITCODE)." }
}

if (-not $PythonPath) {
    # The Windows Store alias can shadow an installed interpreter on PATH.
    $PythonPath = Get-Command python.exe -All -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -notlike '*\Microsoft\WindowsApps\*' } |
        Select-Object -First 1 -ExpandProperty Path
    if (-not $PythonPath) { $PythonPath = 'python' }
}
try {
    & $PythonPath -c 'import sys; sys.exit(sys.version_info < (3, 9))'
    if ($LASTEXITCODE -ne 0) { throw 'Unsupported Python version.' }
} catch {
    throw 'Python 3.9 or later is required. Use -PythonPath to specify python.exe.'
}

$modId = 'kingdomcomerefined'
$source = Join-Path $PSScriptRoot 'mod'
$languages = @('English', 'Russian')
$newTextKeys = @('kcr_exploration_desc', 'kcr_bane_weak_desc', 'kcr_defeat_wakeup',
    'kcr_mentorship_name', 'kcr_mentorship_desc',
    'ui_kcr_mentorship', 'ui_kcr_force_open', 'kcr_force_open_strength_10',
    'kcr_force_open_strength_15', 'kcr_force_open_strength_22', 'kcr_force_open_stamina',
    'kcr_force_open_success', 'kcr_force_open_failure')

foreach ($stage in 'common', 'tables', 'alchemy', 'explorer', 'defeat', 'services', 'force_open', 'localization', 'pack') {
    . (Join-Path $PSScriptRoot "scripts\$stage.ps1")
}

$gameExe = Get-Item -LiteralPath (Join-Path $GamePath 'Bin\Win64MasterMasterSteamPGO\KingdomCome.exe')
if ($gameExe.VersionInfo.ProductVersion -notin '1.5.6', '1.5.6.0') {
    throw "Expected Steam KCD II 1.5.6. Found $($gameExe.VersionInfo.ProductVersion)."
}

$tables = Build-KcrPatches -GamePath $GamePath -SourceDir $source

$archive = Get-GameArchive (Join-Path $GamePath 'Data\Tables.pak')
try {
    $explorerGraph = Build-KcrExplorerGraph -TemplatePath (Join-Path $source 'explorer_graph.xml') `
                                           -Archive $archive -Ids $tables.Ids
} finally {
    $archive.Dispose()
}

$payload = [ordered]@{}
foreach ($path in $tables.Patches.Keys) {
    $payload[$path] = ConvertTo-IndentedXmlText $tables.Patches[$path]
}
$entryScript = "Scripts/Mods/$modId.lua"
$payload[$entryScript] = Get-Content -LiteralPath (Join-Path $source $entryScript) -Raw -Encoding UTF8
foreach ($entry in (Build-KcrDefeat -GamePath $GamePath -SourceDir $source -Ids $tables.Ids).GetEnumerator()) {
    $payload[$entry.Key] = $entry.Value
}
foreach ($entry in (Build-KcrForceOpen -GamePath $GamePath -SourceDir $source).GetEnumerator()) {
    $payload[$entry.Key] = $entry.Value
}

$loc = Read-KcrLocalization -GamePath $GamePath -SourceDir $source -Languages $languages -NewKeys $newTextKeys

$output = Join-Path $PSScriptRoot 'dist'
[void][IO.Directory]::CreateDirectory($output)
$stagePath = Join-Path $output ('.build-' + [Guid]::NewGuid().ToString('N'))
$modFolder = Join-Path $stagePath $modId
try {
    [void][IO.Directory]::CreateDirectory((Join-Path $modFolder 'Data'))
    [void][IO.Directory]::CreateDirectory((Join-Path $modFolder 'Localization'))
    Copy-Item -LiteralPath (Join-Path $source 'mod.manifest') -Destination $modFolder
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'LICENSE') -Destination $modFolder

    $generatedOutput = Join-Path $stagePath 'generated'
    $gameplayFile = Join-Path $stagePath 'gameplay.xml'
    $buffFile = Join-Path $stagePath 'buffs.xml'
    $generatedLocalization = Join-Path $stagePath 'generated-localization'
    [IO.File]::WriteAllText($gameplayFile, (ConvertTo-IndentedXmlText $explorerGraph), [Text.UTF8Encoding]::new($false))
    [IO.File]::WriteAllText($buffFile, $payload["Libs/Tables/rpg/buff__$modId.xml"], [Text.UTF8Encoding]::new($false))
    Invoke-KcrPython services_graphs @($GamePath, $generatedOutput, $gameplayFile, $buffFile, $source, $generatedLocalization)
    Invoke-KcrPython quest_perks @($GamePath, $generatedOutput, $source)

    # Each generator extends a staged PTF table and the preceding localization files.
    $extensions = [ordered]@{ unique_items = 'item/item'; routine = 'rpg/perk' }
    foreach ($generator in $extensions.Keys) {
        $tablePath = "Libs/Tables/$($extensions[$generator])__$modId.xml"
        $tableFile = Join-Path $generatedOutput $tablePath
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($tableFile))
        [IO.File]::WriteAllText($tableFile, $payload[$tablePath], [Text.UTF8Encoding]::new($false))
        Invoke-KcrPython $generator @($GamePath, $generatedOutput, $source, $generatedLocalization)
    }

    foreach ($file in (Get-ChildItem -LiteralPath $generatedOutput -File -Recurse)) {
        $relative = $file.FullName.Substring($generatedOutput.Length + 1).Replace('\', '/')
        $payload[$relative] = [IO.File]::ReadAllBytes($file.FullName)
    }

    Write-KcdPak -Destination (Join-Path $modFolder "Data\$modId.pak") `
                 -StageFolder (Join-Path $stagePath 'data-source') -Entries $payload
    $generatedKeys = $null
    foreach ($language in $languages) {
        $generatedText = [IO.File]::ReadAllBytes((Join-Path $generatedLocalization "$language.xml"))
        $generatedRows = ([xml][Text.Encoding]::UTF8.GetString($generatedText)).SelectNodes('/Table/Row')
        $keys = @($generatedRows | ForEach-Object { $_.SelectSingleNode('Cell[1]').InnerText })
        if (@($keys | Select-Object -Unique).Count -ne $keys.Count -or @($keys | Where-Object { $_ -in $loc.Keys }).Count -ne 0) {
            throw "Duplicate generated localization key in $language."
        }
        if ($null -ne $generatedKeys -and ($keys -join '|') -cne ($generatedKeys -join '|')) {
            throw "Generated localization keys differ in $language."
        }
        $generatedKeys = $keys
        $combined = [xml]$loc.Texts[$language]
        foreach ($row in $generatedRows) {
            [void]$combined.DocumentElement.AppendChild($combined.ImportNode($row, $true))
        }
        Write-KcdPak -Destination (Join-Path $modFolder "Localization\${language}_xml.pak") `
                     -StageFolder (Join-Path $stagePath $language) `
                     -Entries @{ "text__$modId.xml" = ConvertTo-IndentedXmlText $combined }
    }

    $bundle = Join-Path $stagePath 'KingdomComeRefined.zip'
    $members = @(Get-ChildItem -LiteralPath $modFolder -Recurse -File | ForEach-Object {
        $_.FullName.Substring($stagePath.Length + 1).Replace('\', '/')
    })
    Invoke-KcrPython pack_pak (@($bundle, $stagePath) + $members)
    Invoke-KcrPython check_perks @($GamePath, $bundle, '--quiet')

    # Publish only after checking the staged archive. Keep the previous build on failure.
    $release = Join-Path $output 'KingdomComeRefined.zip'
    if ([IO.File]::Exists($release)) {
        [IO.File]::Replace($bundle, $release, (Join-Path $stagePath 'previous.zip'))
    } else {
        [IO.File]::Move($bundle, $release)
    }
    $tableCount = @($payload.Keys | Where-Object { $_ -like 'Libs/Tables/*' }).Count
    Write-Output "Built $release ($tableCount patched tables; $($loc.Keys.Count + $generatedKeys.Count) text keys per language)."
} finally {
    $verified = [IO.Path]::GetFullPath($stagePath)
    if ((Test-Path -LiteralPath $verified -PathType Container) -and
        [IO.Path]::GetDirectoryName($verified) -eq [IO.Path]::GetFullPath($output) -and
        [IO.Path]::GetFileName($verified) -like '.build-*') {
        Remove-Item -LiteralPath $verified -Recurse -Force
    }
}
