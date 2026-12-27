# Extend native hit reactions and inventory transfers for defeat in bandit camps.

function Add-DefeatTreeFragment {
    param([xml]$Document, [Xml.XmlNode]$Parent, [string]$Text)
    $fragment = $Document.CreateDocumentFragment()
    $fragment.InnerXml = $Text
    [void]$Parent.AppendChild($fragment)
}

function Add-DefeatGuard {
    param([xml]$Document, [Xml.XmlNode]$Node)
    $guard = $Document.CreateElement('LuaGate')
    $guard.SetAttribute('code', 'return not (KcrDefeat and KcrDefeat.suppressGameOver())')
    $guard.SetAttribute('saveVersion', '2')
    $then = $Document.CreateElement('Then')
    $then.SetAttribute('canSkip', '1')
    $otherwise = $Document.CreateElement('Else')
    $otherwise.SetAttribute('canSkip', '1')
    [void]$otherwise.AppendChild($Document.CreateElement('Success'))
    [void]$guard.AppendChild($then)
    [void]$guard.AppendChild($otherwise)
    [void]$Node.ParentNode.ReplaceChild($guard, $Node)
    [void]$then.AppendChild($Node)
}

function Get-DefeatData {
    param([string]$GamePath, $Ids)

    # Restrict defeat to generic, fixed bandit-camp inhabitants. Their
    # real soul names and factions identify the region without guessing the map.
    $bandits = [ordered]@{}
    $categories = [ordered]@{ weapon = @(); armor = @(); supplies = @() }
    $settlements = [ordered]@{}
    $archive = Get-GameArchive (Join-Path $GamePath 'Data\Tables.pak')
    try {
        foreach ($part in 'tbuk', 'tkop', 'tvez', 'tzda', 'tzel', 'kgru', 'kkuk', 'knab', 'kopa') {
            $souls = Read-XmlFromArchive $archive "Libs/Tables/rpg/soul__$part.xml"
            foreach ($soul in $souls.SelectNodes('/database/souls/soul')) {
                $name = $soul.GetAttribute('soul_name')
                $faction = $soul.GetAttribute('factionName')
                if ($name -match "^$($part)_man_[0-9]+$" -and
                    $soul.GetAttribute('skald_character_name') -like 'char_GENERIC_MAN_ENEMY_BANDIT_*' -and
                    $soul.GetAttribute('soul_vip_class_id') -eq '0' -and
                    $faction -match '^(trosecko|kutnohorsko)_enemies_bandits_camp') {
                    $bandits[$name.ToLowerInvariant()] = $Matches[1]
                }
            }
        }

        # Only ordinary base-game items are eligible. Named/quest/reward
        # equipment, recipe books, keys and special items are excluded.
        $weapons = @(
            'axeBattle01', 'axeBattle02', 'axeBattle03', 'axeBattle04', 'axeCuman', 'axeFancy', 'axeWork01', 'axeWork02',
            'huntingSwordBasic', 'huntingSwordFalchion', 'huntingSwordGuard', 'huntingSwordMussle', 'huntingSwordSword',
            'longswordBroad', 'longswordCommon', 'longswordOld', 'longswordSturdy',
            'mace01', 'mace02', 'mace03', 'mace04', 'maceClub', 'maceClubSpiked', 'maceHeavy',
            'polearmBardiche', 'polearmGlaive', 'polearmGuisarm', 'polearmMorgenstern', 'polearmPitchfork',
            'polearmPoleaxe', 'polearmSpear', 'polearmVoulge', 'sabreCommon', 'sabreNoble',
            'shortSwordBasilard', 'shortswordBroad', 'shortswordCleaver', 'shortswordCommon', 'shortswordHeavy'
        )
        $food = @('apple', 'appleDried', 'bacon', 'bread', 'kuttenbergBread', 'chicken', 'chickenDried',
                  'cheese', 'cheeseQuarterSmoked', 'salami', 'salamiSmoked', 'sauerkraut', 'herring',
                  'perchSmoked', 'perchDried', 'rabbitMeatSmoked', 'beefSmoked', 'pigTenderloinSmoked')
        $items = Read-XmlFromArchive $archive 'Libs/Tables/item/item.xml'
        foreach ($item in $items.SelectNodes('/database/ItemClasses/*')) {
            if ($item.GetAttribute('IsQuestItem') -eq 'true' -or -not $item.GetAttribute('UIName') -or
                -not $item.GetAttribute('Price') -or [double]::Parse($item.GetAttribute('Price'), [Globalization.CultureInfo]::InvariantCulture) -le 0) {
                continue
            }
            $name = $item.GetAttribute('Name')
            $category = switch ($item.LocalName) {
                'MeleeWeapon' { if ($name -in $weapons) { 'weapon' } }
                'MissileWeapon' { if ($name -match '^(bow_[a-e](?:_[a-c])?|cuman_bow_[ab](?:_b)?|crossbow(?:Light|Medium|Heavy)(?:Cheap|Normal|Fancy)[0-9]+|(?:handgun|hookgun|handgonne)(?:Normal|Fancy)[0-9]+)$') { 'weapon' } }
                { $_ -in 'Armor', 'Hood', 'Helmet' } { if ($name -match '^[A-Za-z]+[0-9]+_m[0-9]+_[A-E][0-9]*$') { 'armor' } }
                'Food' { if ($name -in $food) { 'supplies' } }
                'Herb' { 'supplies' }
            }
            if ($category) { $categories[$category] += $item.GetAttribute('Id') }
        }
        $alchemy = Read-XmlFromArchive $archive 'Libs/Tables/item/item__alchemy.xml'
        foreach ($item in $alchemy.SelectNodes('/database/ItemClasses/Food')) {
            if ($item.GetAttribute('IsQuestItem') -ne 'true' -and
                $item.GetAttribute('Name') -match '^potion_(aesop|antidote|aquaVitalis|artemisia|bard|bowmanBrew|chamomile_decoction|embrocation|hair_o_dog|insomnia|marigold|nighthawk|padfoot|painkiller|stamina)(?:_(?:medium|high|best))?$') {
                $categories.supplies += $item.GetAttribute('Id')
            }
        }
    } finally {
        $archive.Dispose()
    }

    # Public settlement arrival points from the level files. Omit castles,
    # monasteries, army camps and settlements destroyed during quest sequences.
    $pointNames = @{
        trosecko = @('ttkc_fastTravelTroskovicePOI_1', 'ttac_fasttravelTachovPOI_1',
                     'tzel_fasttravelZelejovPOI_1', 'tzel_fasttravelZelejovskyHostinecPOI_1',
                     'tzda_fasttravelZdarPOI_1', 'tvid_fasttravelVidlakPOI_1', 'tpod_fasttravelPodseminskyMlynPOI_')
        kutnohorsko = @('krat_fastTravelRatiboricePOI_1', 'kkut_fastTravelRiverPOI_1', 'kkut_fastTravelCeskaPOI_1',
                        'kkut_fastTravelVinnaPOI_1', 'kkut_fastTravelRadnicniPOI_1', 'kkut_fastTravelChmelnaPOI_1',
                        'kbyl_fastTravelBylanyPOI_1', 'kstr_fastTravelStaraLhotaPOI_1', 'khor_fastTravelHoranyPOI_1',
                        'kcer_fastTravelCertovkaPOI_1', 'kpri_fastTravelPritokyPOI_1', 'kmis_fastTravelMiskovicePOI_1',
                        'kboh_fastTravelBohounovicePOI_1', 'kgru_fastTravelGruntaPOI_1', 'POI11', 'POI12')
    }
    foreach ($region in 'trosecko', 'kutnohorsko') {
        $level = Get-GameArchive (Join-Path $GamePath "Data\Levels\$region\level.pak")
        $points = [ordered]@{}
        try {
            foreach ($entry in $level.Entries) {
                if ($entry.FullName -notmatch '^layers/.*\.xml$' -and $entry.FullName -ne 'objects_mission0.xml') { continue }
                $reader = [IO.StreamReader]::new($entry.Open())
                try { $content = $reader.ReadToEnd() } finally { $reader.Dispose() }
                foreach ($match in [regex]::Matches($content, '<Object\s[^>]*\bIsFastTravel="1"[^>]*/>')) {
                    $point = ([xml]$match.Value).DocumentElement
                    $name = $point.GetAttribute('Name')
                    if ($name -in $pointNames[$region]) {
                        $coordinates = $point.GetAttribute('Pos').Split(',')
                        if ($coordinates.Count -ne 3) { throw "Invalid defeat destination $name" }
                        foreach ($coordinate in $coordinates) { [void][double]::Parse($coordinate, [Globalization.CultureInfo]::InvariantCulture) }
                        $points[$name] = $coordinates
                    }
                }
            }
        } finally {
            $level.Dispose()
        }
        if ($points.Count -ne $pointNames[$region].Count) { throw "Missing defeat destinations in $region." }
        $settlements[$region] = $points
    }

    if ($bandits.Count -eq 0 -or @($categories.Values | Where-Object { $_.Count -eq 0 }).Count -gt 0) {
        throw 'Defeat requires bandits and all three loot categories.'
    }
    # Produce one Lua chunk so the data is local and script load order is immaterial.
    $lines = [Collections.Generic.List[string]]::new()
    $lines.Add("local kcrProtection = `"$($Ids.defeatProtection)`"")
    $lines.Add("local kcrRecoveryProtection = `"$($Ids.defeatRecovery)`"")
    $lines.Add('local kcrBandits = {')
    foreach ($name in $bandits.Keys) { $lines.Add("    [`"$name`"] = `"$($bandits[$name])`",") }
    $lines.Add('}')
    $lines.Add('local kcrLootCategories = {')
    foreach ($category in $categories.Values) {
        $lines.Add('    {')
        foreach ($guid in $category) { $lines.Add("        `"$guid`",") }
        $lines.Add('    },')
    }
    $lines.Add('}')
    $lines.Add('local kcrSettlements = {')
    foreach ($region in $settlements.Keys) {
        $lines.Add("    $region = {")
        foreach ($name in $settlements[$region].Keys) {
            $xyz = $settlements[$region][$name]
            $lines.Add("        { name = `"$name`", x = $($xyz[0]), y = $($xyz[1]), z = $($xyz[2]) },")
        }
        $lines.Add('    },')
    }
    $lines.Add('}')
    return $lines -join "`n"
}

function Build-KcrDefeat {
    param([string]$GamePath, [string]$SourceDir, $Ids)
    $patches = [ordered]@{}
    $data = Get-DefeatData -GamePath $GamePath -Ids $Ids
    $patches['Scripts/Mods/kcr_defeat.lua'] = $data + "`n" + (Get-Content (Join-Path $SourceDir 'Scripts/Mods/kcr_defeat.lua') -Raw -Encoding UTF8)

    $archive = Get-GameArchive (Join-Path $GamePath 'Data\Scripts.pak')
    try {
        $path = 'AI/player/switch/switch.xml'
        $switch = Read-XmlFromArchive $archive $path
        $root = Get-XmlNode $switch '/BehaviorTrees/BehaviorTree[@name="root"]'
        $variables = Get-XmlNode $root 'Variables'
        $types = [ordered]@{
            kcrBlocked = '_bool'; kcrArmed = '_bool'; kcrPrepared = '_bool'; kcrPosition = 'vec3'
            kcrX = '_float'; kcrY = '_float'; kcrZ = '_float'
        }
        foreach ($name in $types.Keys) {
            Add-DefeatTreeFragment $switch $variables "<Variable name='$name' type='$($types[$name])' values='' isPersistent='0' form='single' />"
        }

        # Preserve the existing hit notification and add the actual attacker
        # from the message, including invalidation on non-melee damage.
        $hit = Get-XmlNode $root './/ProcessMessage[@variable="$hitReaction" and @inbox="''hitReaction''"]/Function_player_handleHitReaction'
        $sequence = $switch.CreateElement('Sequence')
        [void]$hit.ParentNode.ReplaceChild($sequence, $hit)
        [void]$sequence.AppendChild($hit)
        Add-DefeatTreeFragment $switch $sequence @'
<IfCondition failOnCondition="false" condition="$hitReaction.hitStrength ~= $enum:HitReactionStrength.Zero">
    <IfElseCondition failOnCondition="false" condition="$hitReaction.hitType == $enum:HitReactionType.Melee" saveVersion="2">
        <Then canSkip="1"><ExecuteLua code="if KcrDefeat then KcrDefeat.hit(data.hitReaction.attacker, true) end" /></Then>
        <Else canSkip="1"><ExecuteLua code="if KcrDefeat then KcrDefeat.hit(data.hitReaction.attacker, false) end" /></Else>
    </IfElseCondition>
</IfCondition>
'@

        # Check real game contexts directly in the native tree. The scoped
        # vanilla preset suppresses vanilla robbery, hangover teleport and
        # unconscious time skip for the duration of the protected encounter.
        $checks = foreach ($context in 'Battle', 'cutsceneIsRunning', 'NoPlayerCombat', 'crime_playerInPunishment',
                                      'crime_questPunishmentOverride', 'disableHangoverTeleport',
                                      'utokNaMalesov_battle', 'oblehaniSuchdole_Battle', 'crime_killUnconsciousPlayerOnRepeatedResolve') {
            "<GameContextCheck context='$context' saveVersion='2'><Then canSkip='1'><Expression expressions='`$kcrBlocked = true' /></Then></GameContextCheck>"
        }
        $branch = @'
<While doFail="false" propagateChildFail="false" condition="true">
    <Sequence>
        <Expression expressions="$kcrBlocked = false" />
        CONTEXT_CHECKS
        <ExecuteLua code="data.kcrArmed = KcrDefeat ~= nil and KcrDefeat.update(data.kcrBlocked)" />
        <IfElseCondition failOnCondition="false" condition="$kcrArmed" saveVersion="2">
            <Then canSkip="1">
                <GameContextPreset preset="crime_suppressUnconsciousPlayerShenanigans">
                    <Sequence>
                        <Wait duration="'150ms'" timeType="GameTime" doFail="false" variation="" />
                        <ExecuteLua code="data.kcrPrepared = KcrDefeat ~= nil and KcrDefeat.prepare(data)" />
                        <IfElseCondition failOnCondition="false" condition="$kcrPrepared" saveVersion="2">
                            <Then canSkip="1">
                              <LuaWrapper onEnter="" onExit="if KcrDefeat then KcrDefeat.abortIfPending() end">
                                <Sequence>
                                    <ExecuteLua code="KcrDefeat.transfer()" />
                                    <Expression expressions="$kcrPosition.x = $kcrX &#10;$kcrPosition.y = $kcrY &#10;$kcrPosition.z = $kcrZ" />
                                    <SuppressFailure>
                                        <Function_callInterrupt_teleport positionVec3="$kcrPosition" positionWuid="" useWuidPosition="false" nodeLabel="91840002" />
                                    </SuppressFailure>
                                    <Wait duration="'1s'" timeType="GameTime" doFail="false" variation="" />
                                    <ExecuteLua code="KcrDefeat.finish()" />
                                </Sequence>
                              </LuaWrapper>
                            </Then>
                            <Else canSkip="1"><Success /></Else>
                        </IfElseCondition>
                    </Sequence>
                </GameContextPreset>
            </Then>
            <Else canSkip="1"><Wait duration="'250ms'" timeType="GameTime" doFail="false" variation="" /></Else>
        </IfElseCondition>
    </Sequence>
</While>
'@
        $branch = $branch.Replace('CONTEXT_CHECKS', ($checks -join "`n"))
        $parallel = Get-XmlNode $root 'Root/Behavior/Parallel'
        Add-DefeatTreeFragment $switch $parallel $branch
        Add-KcrRestHooks $switch
        $patches[$path] = ConvertTo-IndentedXmlText $switch

        # The AI invokes GameOver independently of the health system. Keep
        # these paths intact unless the actual defeat transaction is active.
        foreach ($path in 'AI/npc/basic/switch/interrupt_attack.xml', 'AI/crime/playerUnconsciousAfterSkirmishResolve.xml') {
            $tree = Read-XmlFromArchive $archive $path
            $nodes = @($tree.SelectNodes('/BehaviorTrees/BehaviorTree/Root//GameOver[@Reason="DiedWhileUnconscious"]'))
            if ($nodes.Count -eq 0) { throw "Expected unconscious GameOver in $path." }
            foreach ($node in $nodes) { Add-DefeatGuard $tree $node }
            $patches[$path] = ConvertTo-IndentedXmlText $tree
        }
    } finally {
        $archive.Dispose()
    }
    return $patches
}
