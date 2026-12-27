# Expand the template into one discovery trigger per POI type.

function Build-KcrExplorerGraph {
    param(
        [Parameter(Mandatory)][string]$TemplatePath,
        [Parameter(Mandatory)]$Archive,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Ids
    )
    $graph = [xml](Get-Content -LiteralPath $TemplatePath -Raw -Encoding UTF8)
    $nodes = Get-XmlNode $graph '/Database/Skald/Gameplay/Nodes'

    $triggers = $nodes.SelectNodes('POIDiscoveryStatusChangedTrigger')
    if ($triggers.Count -ne 1) { throw "Explorer template needs exactly one POI trigger, got $($triggers.Count)." }
    $triggerTemplate = $triggers.Item(0)

    Set-XmlNodeAttribute $nodes 'Function[@Name=''explorer_learned'']/Constant[@Name=''ScriptPerk'']' 'Value' $Ids.explorer
    $noBuff = Get-XmlNode $nodes 'IfFunction[@Name=''check_exploration_buff'']'
    Set-XmlNodeAttribute $noBuff 'Constant[@Name=''BuffTag'']' 'Value' $Ids.explorerBuffTag

    $award = Get-XmlNode $nodes 'Function[@Name=''apply_exploration_buff'']'
    Set-XmlNodeAttribute $award 'Constant[@Name=''Buff'']' 'Value' $Ids.explorerBuff
    Set-XmlNodeAttribute $award 'Constant[@Name=''ParentPerk'']' 'Value' $Ids.explorer

    $poi = Read-XmlFromArchive $Archive 'Libs/Tables/rpg/poi_type.xml'
    $index = 0
    foreach ($type in $poi.SelectNodes('/database/poi_types/poi_type')) {
        $index++
        $trigger = $triggerTemplate.CloneNode($true)
        $triggerName = "discover_$index"
        $trigger.SetAttribute('Name', $triggerName)
        $trigger.SetAttribute('PositionY', ([string]($index * 110)))
        Set-XmlNodeAttribute $trigger 'Constant[@Name=''POIType'']' 'Value' $type.GetAttribute('poi_type_id')
        [void]$nodes.AppendChild($trigger)

        $edge = $graph.CreateElement('Edge')
        $edge.SetAttribute('From', "$triggerName.OnDiscovered")
        $edge.SetAttribute('To', 'Exec')
        [void]$noBuff.AppendChild($edge)
    }
    if ($index -eq 0) { throw 'No POI types were found.' }
    [void]$nodes.RemoveChild($triggerTemplate)

    return $graph
}
