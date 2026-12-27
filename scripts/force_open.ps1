# Add Force Open to the original lockpickable interactions and reuse the
# native NPC lockpicking response for the sound of a force attempt.

function Add-KcrForceOpenAction {
    param($Archive, [string]$Path, [string]$Class)

    $entry = $Archive.GetEntry($Path)
    if (-not $entry) { throw "Missing force-open entity script: $Path" }
    $reader = [IO.StreamReader]::new($entry.Open(), [Text.Encoding]::UTF8)
    try { $content = $reader.ReadToEnd() } finally { $reader.Dispose() }

    $pattern = '(?ms)^function ' + [regex]::Escape($Class) + ':GetActions\(user, firstFast\)\r?\n.*?^([ \t]*return output\r?\n)end\b'
    $matches = [regex]::Matches($content, $pattern)
    if ($matches.Count -ne 1) { throw "Expected one $Class.GetActions return in $Path." }
    $insertion = $matches[0].Groups[1].Index
    return $content.Insert($insertion, "`tif KcrForceOpen then KcrForceOpen.addAction(self, user, firstFast, output) end`r`n")
}

function Build-KcrForceOpen {
    param([string]$GamePath, [string]$SourceDir)

    $patches = [ordered]@{}
    $luaPath = 'Scripts/Mods/kcr_force_open.lua'
    $patches[$luaPath] = Get-Content -LiteralPath (Join-Path $SourceDir $luaPath) -Raw -Encoding UTF8

    $archive = Get-GameArchive (Join-Path $GamePath 'Data\Scripts.pak')
    try {
        $doorPath = 'Scripts/Entities/Doors/AnimDoor.lua'
        $stashPath = 'Scripts/Entities/WH/Stash/AnimStash.lua'
        $patches[$doorPath] = Add-KcrForceOpenAction $archive $doorPath 'AnimDoor'
        $patches[$stashPath] = Add-KcrForceOpenAction $archive $stashPath 'Stash'

        $soundPath = 'AI/npc/basic/switch/handleStimulusSound.xml'
        $sound = Read-XmlFromArchive $archive $soundPath
        $tree = Get-XmlNode $sound '/BehaviorTrees/BehaviorTree[@name="switch_handleStimulusSound"]'
        $variables = Get-XmlNode $tree 'Variables'
        foreach ($entry in @{ kcrForceSound = '_bool'; kcrForceLock = '_wuid'; kcrForcePosition = 'vec3' }.GetEnumerator()) {
            Add-DefeatTreeFragment $sound $variables "<Variable name='$($entry.Key)' type='$($entry.Value)' values='' isPersistent='0' form='single' />"
        }

        $nativeBranch = Get-XmlNode $tree 'Root//IfCondition[@condition="$stimulus.kind == $enum:sound.lockpick"]'
        $forceBranch = $nativeBranch.CloneNode($true)
        $forceBranch.SetAttribute('condition', '$kcrForceSound')

        # The ordinary minigame locates the current lock through its graph link.
        # Force Open knows the lock at the actual sound source. Everything after
        # this lookup remains the native legal-ownership and eyewitness logic.
        $search = Get-XmlNode $forceBranch './/GraphSearch[contains(@SubGraph,"lockpick")]'
        $lookup = $sound.CreateElement('Expression')
        $lookup.SetAttribute('expressions', '$lock = $kcrForceLock')
        [void]$search.ParentNode.ReplaceChild($lookup, $search)
        foreach ($node in $forceBranch.SelectNodes('.//*[@nodeLabel]')) {
            $node.RemoveAttribute('nodeLabel')
        }

        $switch = $nativeBranch.ParentNode
        if ($switch.Name -ne 'Switch') { throw 'Unexpected lockpicking sound branch.' }
        [void]$switch.InsertBefore($forceBranch, $switch.FirstChild)

        $detection = $sound.CreateDocumentFragment()
        $detection.InnerXml = @'
<Expression expressions="$kcrForceSound = false" />
<IfCondition failOnCondition="false" condition="$stimulus.kind == $enum:sound.door">
    <Sequence>
        <Expression expressions="$kcrForcePosition = $stimulus.position" />
        <ExecuteLua code="data.kcrForceSound = KcrForceOpen ~= nil and KcrForceOpen.selectSoundLock(data)" />
    </Sequence>
</IfCondition>
'@
        [void]$switch.ParentNode.InsertBefore($detection, $switch)
        $patches[$soundPath] = ConvertTo-IndentedXmlText $sound
    } finally {
        $archive.Dispose()
    }
    return $patches
}
