# Shared helpers for the KCD2 table patcher and pak writer.

Add-Type -AssemblyName System.IO.Compression.FileSystem

function Get-GameArchive {
    param([Parameter(Mandatory)][string]$Path)
    return [IO.Compression.ZipFile]::OpenRead($Path)
}

function Read-XmlFromArchive {
    param(
        [Parameter(Mandatory)]$Archive,
        [Parameter(Mandatory)][string]$Path
    )
    $entry = $Archive.GetEntry($Path)
    if (-not $entry) { throw "Missing archive entry: $Path" }
    $stream = $entry.Open()
    try {
        $document = [xml]::new()
        $document.Load($stream)
        return $document
    } finally {
        $stream.Dispose()
    }
}

function ConvertTo-IndentedXmlText {
    param([Parameter(Mandatory)][xml]$Document)
    $settings = [Xml.XmlWriterSettings]::new()
    $settings.Encoding = [Text.UTF8Encoding]::new($false)
    $settings.Indent = $true
    $stream = [IO.MemoryStream]::new()
    $writer = [Xml.XmlWriter]::Create($stream, $settings)
    try {
        $Document.Save($writer)
        $writer.Flush()
        return $settings.Encoding.GetString($stream.ToArray())
    } finally {
        $writer.Dispose()
        $stream.Dispose()
    }
}

function Get-XmlNode {
    param(
        [Parameter(Mandatory)]$Node,
        [Parameter(Mandatory)][string]$Query
    )
    $found = $Node.SelectNodes($Query)
    if ($found.Count -ne 1) { throw "Expected one node for '$Query', got $($found.Count)." }
    return $found.Item(0)
}

function Set-XmlNodeAttribute {
    param(
        [Parameter(Mandatory)]$Node,
        [Parameter(Mandatory)][string]$Query,
        [Parameter(Mandatory)][string]$Name,
        [AllowEmptyString()][AllowNull()][string]$Value
    )
    (Get-XmlNode $Node $Query).SetAttribute($Name, $Value)
}
