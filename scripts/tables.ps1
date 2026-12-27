# Copy only modified rows into PTF patches to retain all other game attributes.

$script:ModId = 'kingdomcomerefined'

# Fixed identifiers for everything the mod introduces, so re-running the build stays stable.
$script:Ids = [ordered]@{
    normalPerk        = '3dd7d032-c671-4c06-8b4a-c7512df59569'
    normalBuff        = 'd0959565-8a11-428c-aa6d-a960e9cd403e'
    normalNumbskull   = '4b2dab80-8126-4a01-b94b-02e6eaba7707'
    explorer          = '34e03c47-de53-482f-b3f5-555e7e36d70c'
    explorerBuff      = '739d9dcd-68e8-4bfb-9871-cb2c2bcf0847'
    explorerBuffTag   = '23'
    saddler           = 'a51cc53f-634c-40f3-b727-1a2990d24bc7'
    saddlerHorsePerk  = '1f3514d7-b378-44d2-b96f-3277eaf583d5'
    saddlerHorseBuff  = '6bae2f19-e936-4280-8502-0fef487ad7a0'
    normalHorsePerk   = 'a959695a-d5e0-4dad-97c7-2a8d4934220e'
    normalHorseBuff   = '68f5310d-76e3-453d-ba39-435fb0ae318e'
    lifesaver         = 'e2c65107-48dc-451b-b3b4-cbdc3a1b869c'
    numbskullBuff     = '3569eadc-0823-48c3-92ec-561d6c440acf'
    hardcorePerk      = '01c3b32a-5751-4c98-b6ab-258d02370382'
    punchableFace     = 'e0346fbc-1ba6-40c2-91dc-b88a186d5ec2'
    defeatProtection = 'a27372e4-17a5-46c1-98d2-7c1491d60a01'
    defeatRecovery   = 'a27372e4-17a5-46c1-98d2-7c1491d60a02'
}

function Get-TableSource {
    param(
        [Parameter(Mandatory)][System.Collections.IDictionary]$Context,
        [Parameter(Mandatory)][string]$Part
    )
    # Source documents are read-only. Edit-TableRow imports a separate copy.
    if (-not $Context.Sources.ContainsKey($Part)) {
        $Context.Sources[$Part] = Read-XmlFromArchive $Context.Archive "Libs/Tables/$Part.xml"
    }
    return $Context.Sources[$Part]
}

function Get-PatchRows {
    param(
        [Parameter(Mandatory)][System.Collections.IDictionary]$Context,
        [Parameter(Mandatory)][string]$Table,
        [Parameter(Mandatory)][xml]$Source
    )
    $path = "Libs/Tables/${Table}__${script:ModId}.xml"
    if (-not $Context.Patches.Contains($path)) {
        $patch = [xml]::new()
        [void]$patch.AppendChild($patch.CreateXmlDeclaration('1.0', 'utf-8', $null))
        $root = $patch.ImportNode($Source.DocumentElement, $false)
        [void]$patch.AppendChild($root)
        [void]$root.AppendChild($patch.ImportNode($Source.DocumentElement.FirstChild, $false))
        $Context.Patches[$path] = $patch
    }
    return $Context.Patches[$path].DocumentElement.FirstChild
}

function Edit-TableRow {
    <# Copies one vanilla row into the patch and overrides the listed attributes.
       A $null value removes the attribute. #>
    param(
        [Parameter(Mandatory)][System.Collections.IDictionary]$Context,
        [Parameter(Mandatory)][string]$Table,
        [Parameter(Mandatory)][string]$SourcePart,
        [Parameter(Mandatory)][string]$Filter,
        [Parameter(Mandatory)][hashtable]$Attributes
    )
    $source = Get-TableSource $Context $SourcePart
    $found = $source.SelectNodes("/database/*/*[$Filter]")
    if ($found.Count -ne 1) {
        throw "Expected one row in $SourcePart for $Filter, got $($found.Count)."
    }
    $rows = Get-PatchRows $Context $Table $source
    $row = $rows.OwnerDocument.ImportNode($found.Item(0), $true)
    foreach ($key in $Attributes.Keys) {
        if ($null -eq $Attributes[$key]) {
            $row.RemoveAttribute($key)
        } else {
            $row.SetAttribute($key, $Attributes[$key])
        }
    }
    [void]$rows.AppendChild($row)
}

function Add-TableRow {
    param(
        [Parameter(Mandatory)][System.Collections.IDictionary]$Context,
        [Parameter(Mandatory)][string]$Table,
        [Parameter(Mandatory)][string]$Element,
        [Parameter(Mandatory)][System.Collections.IDictionary]$Attributes
    )
    $source = Get-TableSource $Context $Table
    $rows = Get-PatchRows $Context $Table $source
    $row = $rows.OwnerDocument.CreateElement($Element)
    foreach ($key in $Attributes.Keys) { $row.SetAttribute($key, $Attributes[$key]) }
    [void]$rows.AppendChild($row)
}

function Build-KcrPatches {
    <# Reads the shipped tables and produces every table patch the mod ships. #>
    param(
        [Parameter(Mandatory)][string]$GamePath,
        [Parameter(Mandatory)][string]$SourceDir
    )

    $culture = [Globalization.CultureInfo]::InvariantCulture
    $id = $script:Ids
    $normalPerk = $id.normalPerk
    $archive = Get-GameArchive (Join-Path $GamePath 'Data\Tables.pak')
    $context = @{
        Archive = $archive
        Sources = @{}
        Patches = [ordered]@{}
    }
    try {
        # Normal mode gets its own perk root so Hardcore-only rules can be ported selectively.
        Edit-TableRow $context 'game_mode' 'game_mode' "@game_mode_name='normal'" @{ player_perk_id = $normalPerk }
        Add-TableRow $context 'rpg/perk' 'perk' ([ordered]@{
            autolearnable = 'false'; perk_id = $normalPerk; perk_name = 'KCR: Normal'; visibility = '0'
            exclude_in_game_mode = '2'
        })
        Add-TableRow $context 'rpg/perk' 'perk' ([ordered]@{
            autolearnable = 'false'; perk_id = $id.normalNumbskull; perk_name = 'KCR: Numbskull'; visibility = '1'
            metaperk_id = $normalPerk; exclude_in_game_mode = '2'; icon_id = 'hardcore_numbscull'
            perk_ui_desc = 'perk_hardcore_numbskull_desc'; perk_ui_name = 'perk_hardcore_numbskull_name'
            perk_ui_lore_desc = 'perk_hardcore_numbskull_lore_desc'
        })
        Add-TableRow $context 'rpg/perk_buff' 'perk_buff' ([ordered]@{
            perk_id = $id.normalNumbskull; buff_id = $id.numbskullBuff
        })
        Add-TableRow $context 'rpg/perk' 'perk' ([ordered]@{
            autolearnable = 'false'; perk_id = $id.saddlerHorsePerk; perk_name = 'KCR: Saddler Horse'; visibility = '0'
        })
        Add-TableRow $context 'rpg/perk' 'perk' ([ordered]@{
            autolearnable = 'false'; perk_id = $id.normalHorsePerk; perk_name = 'KCR: Normal Horse'; visibility = '0'
        })

        $perks = [ordered]@{
            # Next to Godliness: detach only the washing ability. IsClean stays on its own child.
            '03154d4b-8a33-425f-ac1a-7520a6d1e138' = @{ metaperk_id = $null }
            # Enthusiast becomes Creative Soul's brewing-only effect, like the hidden
            # components of Locksmith. Keep the native one-buff-per-perk links.
            '47a2cb9d-1932-4eba-aaf5-cd21f3a2ffe2' = @{
                metaperk_id = '61210951-7d08-4dbd-9d51-c264b5da9ee2'
                level = $null; visibility = '0'; skill_selector = $null; stat_selector = '2'
            }
            '3707dd4a-4fe4-469a-a21c-c8f56173775e' = @{ metaperk_id = $id.lifesaver; level = $null; visibility = '1' } # Hunt!
            '9e55e361-2eff-4971-9be6-98f31b652927' = @{ metaperk_id = $id.lifesaver; level = $null; visibility = '1' } # Search!
            'faef0e75-4d45-4ad0-8f15-043e492dde48' = @{ metaperk_id = $id.lifesaver; level = $null; visibility = '1' } # Bark!
            '3ea42b1b-4982-4733-9f9a-e13948957fb1' = @{ metaperk_id = $normalPerk; level = $null; visibility = '1' } # Shieldbreaker
            '99da9f60-09ec-436b-b436-8a696ee85d98' = @{ metaperk_id = $normalPerk; level = $null; visibility = '1' } # Keeping a Distance
            'c7e2a2ed-45a2-4794-9c20-b8fddc1c6000' = @{ metaperk_id = $normalPerk; level = $null; visibility = '1' } # Liberal Arts
            '814e5759-afa4-4fbb-a10c-4d071dff471b' = @{ metaperk_id = $normalPerk }                    # Liberal Arts system perk
            '83a8b86a-9ff1-4e2f-a4ba-fc6530dce122' = @{ stat_selector = $null }                         # Pack Mule -> Main Level
            'c61a9b80-93a1-4f45-a090-371f001fe8e9' = @{ stat_selector = '0' }                           # Well-Built -> Strength
            # Spread the crowded opening tiers and keep alternatives together.
            'da71a40a-302e-4824-b11b-cf5f78e14262' = @{ level = '10' } # Memorable
            '0f3cffa7-d80b-4688-934d-784a09269f60' = @{ level = '12' } # Driven by Vengeance
            '92501954-61b7-4206-9fe0-878f476c0460' = @{ level = '14' } # Undaunted Cavalier
            '31f0a49b-8aec-49b5-ad71-39e4b7309fd9' = @{ level = '16' } # Night Crawler
            '11b18b4f-eca4-4f5c-ad0e-4bf87fc579d0' = @{ level = '18' } # Blood of Siegfried
            '85e9756f-7b18-4842-bf94-004aceec5af5' = @{ level = '18' } # Local Hero
            'b444e235-3b8b-49f6-af5e-0a568d2cc5fc' = @{ level = '16' } # Ladies' Man
            '0686a79e-b295-4fa3-b59b-a938a952edad' = @{ level = '14' } # Against All Odds
            '25fa2cc7-3a63-4599-b041-f4398a7bccf2' = @{ level = '18' } # One Man Army
            '61826147-3c68-42a6-ae44-d76f46ef556a' = @{ level = '10' } # Tendon Slicer
            'dbb25349-54fe-48fe-aff9-15ee23c3f3e2' = @{ level = '10' } # Salvo
            '88258f92-4052-461a-b4d7-3ac3bc0f74bb' = @{ level = '10' } # Helping Hand
            '9ddb6329-3793-480e-a8d3-2b0f69371ea6' = @{ level = '10' } # Thorough Maintenance
            '7117a4ec-fbba-4a7b-8068-00cbde826cf6' = @{ level = '12' } # Towering Menace (requires Knight Training)
            '61238790-d336-4e29-b85c-ee0dc216bf7f' = @{ level = '8' }  # Hellhound
            '6a32be0f-8a74-4354-b785-4af96b9bb28b' = @{ level = '8' }  # Contemplative
            '7aa46261-461a-457f-86b8-e982c0e520a0' = @{ level = '10' } # Fleeting Shadow
            $id.explorer = @{ level = '10' }                                                              # Explorer
        }

        # GameplayHidden perks have no purchase level and survive the native Respec buff.
        $questRewards = Get-Content -LiteralPath (Join-Path $SourceDir 'quest_perks.json') -Raw -Encoding UTF8 | ConvertFrom-Json
        $perkSource = Get-TableSource $context 'rpg/perk__kcd2'
        foreach ($reward in $questRewards) {
            $awarded = [Collections.Generic.HashSet[string]]::new()
            foreach ($perkName in $reward.perks) {
                $rows = $perkSource.SelectNodes("/database/*/perk[@perk_name='$perkName']")
                if ($rows.Count -ne 1) { throw "Expected one perk named '$perkName'." }
                $row = $rows.Item(0)
                $perkId = $row.GetAttribute('perk_id')
                if ($row.GetAttribute('visibility') -ne '2' -or -not $row.HasAttribute('level') -or $perks.Contains($perkId)) {
                    throw "Quest reward '$perkName' is not a unique level-based perk."
                }
                if ($row.HasAttribute('parent_id') -and -not $awarded.Contains($row.GetAttribute('parent_id'))) {
                    throw "Quest reward '$perkName' requires its parent perk to be awarded first."
                }
                $perks[$perkId] = @{ level = $null; visibility = '1'; autolearnable = 'false' }
                [void]$awarded.Add($perkId)
            }
        }
        # Apply the floor only to perks still sold for points after all grants and transfers.
        $firstLevel = '8'
        foreach ($row in $perkSource.SelectNodes("/database/*/perk[@visibility='2' and @autolearnable='false' and @level < $firstLevel]")) {
            $perkId = $row.GetAttribute('perk_id')
            if (-not $perks.Contains($perkId)) { $perks[$perkId] = @{} }
            if (-not $perks[$perkId].ContainsKey('level')) { $perks[$perkId].level = $firstLevel }
        }
        foreach ($perkId in $perks.Keys) {
            Edit-TableRow $context 'rpg/perk' 'rpg/perk__kcd2' "@perk_id='$perkId'" $perks[$perkId]
        }

        # These limits are read when the RPG system builds the per-skill point schedules.
        foreach ($setting in @{ MaxPerkPoints = '9'; MinLeftoverPerks = '2'; MinLevelForPerkPoints = $firstLevel }.GetEnumerator()) {
            Add-TableRow $context 'rpg/rpg_param' 'rpg_param' ([ordered]@{
                rpg_param_key = $setting.Key; rpg_param_value = $setting.Value
            })
        }

        # The base Revenant uses the engine default; Revenant II overrides that cap.
        Add-TableRow $context 'rpg/rpg_param' 'rpg_param' ([ordered]@{
            rpg_param_key = 'RevenantBuffMaxHealthRegeneration'; rpg_param_value = '0.35'
        })
        Edit-TableRow $context 'rpg/perk_rpg_param_override' 'rpg/perk_rpg_param_override' "@perk_id='f7606b14-dea2-4b48-8057-cfd2bf7a33e7' and @rpg_param_key='RevenantBuffMaxHealthRegeneration'" @{
            rpg_param_value = '0.60'
        }

        # Keep reputation changes closer to the people and settlements involved.
        $propagation = [ordered]@{
            ReputationPropagationCoefCap = '0.05'
            ReputationSpatialPrapagation = '0.10'
            ReputationSpatialPropagationDistance = '200'
        }
        foreach ($setting in $propagation.GetEnumerator()) {
            Edit-TableRow $context 'rpg/rpg_param' 'rpg/rpg_param' "@rpg_param_key='$($setting.Key)'" @{
                rpg_param_value = $setting.Value
            }
        }

        # Widen the price gap at low reputation while preserving prices at maximum reputation.
        foreach ($setting in @{ BarterPriceSellRepCoef = '1.65'; BarterPriceSellRepMultip = '-0.65' }.GetEnumerator()) {
            Add-TableRow $context 'rpg/rpg_param' 'rpg_param' ([ordered]@{
                rpg_param_key = $setting.Key; rpg_param_value = $setting.Value
            })
        }

        $tuning = [ordered]@{
            PerkBalancedDietActivationTime = '24'
            BordererSprintBuffChargingDuration = '6'
            FoodPoisoningMinHealthEffectSpeed = '0.12'
            FoodPoisoningMaxHealthEffectSpeed = '0.60'
        }
        $hardcore = Get-TableSource $context 'rpg/perk_rpg_param_override'
        foreach ($key in 'CombatAutoAttackDelayIncreasePerAttacker',
                         'CombatMovePlayerSecondaryAttackerHuntMultiplier',
                         'CombatMovePlayerSecondaryAttackerSpeedMultiplier',
                         'RepairPriceModif',
                         'StealthTimeWarpSpeed',
                         'TimeWarpPBFadeSpeedForOpp',
                         'TimeWarpPBFadeSpeedForPlayer',
                         'TimewarpStealthPBSpeedForOpp',
                         'TimewarpSyncPBSpeedForOpp') {
            $row = $hardcore.SelectSingleNode("//perk_rpg_param_override[@perk_id='$($id.hardcorePerk)' and @rpg_param_key='$key']")
            if (-not $row) { throw "Missing Hardcore setting: $key" }
            $tuning[$key] = $row.GetAttribute('rpg_param_value')
        }
        # Transfer the combat modifiers without enabling the full Punchable Face perk.
        foreach ($key in 'CombatLevelMinToCombatRPGBonus',
                         'CombatLevelToRelativeAttackIncrease',
                         'CombatLevelToRelativeHealthLossDecrease') {
            $row = $hardcore.SelectSingleNode("//perk_rpg_param_override[@perk_id='$($id.punchableFace)' and @rpg_param_key='$key']")
            if (-not $row) { throw "Missing Punchable Face setting: $key" }
            $tuning[$key] = $row.GetAttribute('rpg_param_value')
        }
        foreach ($key in $tuning.Keys) {
            Add-TableRow $context 'rpg/perk_rpg_param_override' 'perk_rpg_param_override' ([ordered]@{
                perk_id = $normalPerk; rpg_param_key = $key; rpg_param_value = $tuning[$key]
            })
        }

        # Apply Hardcore trade and bleeding, plus KCR's damage, healing, and reputation tuning.
        Add-TableRow $context 'rpg/buff' 'buff' ([ordered]@{
            buff_id = $id.normalBuff; buff_class_id = '4'; buff_exclusivity_id = '1'; buff_lifetime_id = '1'
            buff_name = 'kcr_normal_balance'; buff_params = 'bma-0.15,sma+0.15,grm*1.25,hlh*1.1,psp*0.75,ibi*0.75'; duration = '-1'
            icon_id = '0'; implementation = 'Cpp:Constant'; is_persistent = 'true'
        })
        Add-TableRow $context 'rpg/perk_buff' 'perk_buff' ([ordered]@{ buff_id = $id.normalBuff; perk_id = $normalPerk })

        # A short, nonpersistent protection lease, refreshed only in eligible combat.
        # Unlike the vanilla player immortality buff, it permits the unconscious transition.
        Add-TableRow $context 'rpg/buff' 'buff' ([ordered]@{
            buff_id = $id.defeatProtection; buff_class_id = '15'; buff_exclusivity_id = '1'
            buff_lifetime_id = '0'; buff_name = 'kcr_defeat_protection'; buff_params = 'imm=1'
            duration = '2'; icon_id = '0'; implementation = 'Cpp:BasicTimed'; is_persistent = 'false'
        })
        Add-TableRow $context 'rpg/buff' 'buff' ([ordered]@{
            buff_id = $id.defeatRecovery; buff_class_id = '15'; buff_exclusivity_id = '1'
            buff_lifetime_id = '0'; buff_name = 'kcr_defeat_recovery'; buff_params = 'imm=1,ufo*0'
            duration = '10'; icon_id = '0'; implementation = 'Cpp:BasicTimed'; is_persistent = 'false'
        })

        $buffs = [ordered]@{
            perk_enthusiast = @{ buff_params = 'dig=0' }
            perk_vanguard = @{ buff_params = 'sls*0.8' }
            # Creeping Phantom and Leshy keep the first rank active alongside the second.
            perk_plizivej_prizrak = @{ buff_params = 'rms*1.10' }
            perk_plizivej_prizrak_ii = @{ buff_params = 'rms*1.10' }
            perk_ghillie_suit = @{ buff_params = 'srg*1.05,smi*0.5,strength+1,agility+1,vitality+1,stealth+2' }
            perk_ghillie_suit_ii = @{ buff_params = 'srg*1.05,strength+1,agility+1,stealth+1' }
            perk_runaway_boy = @{ buff_params = 'Sprint+0.75' }
            perk_battle_cry = @{ buff_params = 'wat*1.05' }
            perk_battle_cry_ii = @{ buff_params = 'wat*1.10' }
            perk_razor_sharp = @{ buff_params = 'sla*1.05' }
            perk_seven_league_boots_ii = @{ buff_params = 'StaminaSprint*0.8' }
            perk_opilecke_stesti = @{ buff_params = 'thievery+3' }
            perk_heavy_duty = @{ buff_params = 'craftsmanship+3' }
            perk_pub_brawler = @{ buff_params = 'weapon_unarmed+3' }
            perk_defender_companion = @{ buff_params = 'dmh*0.75' }
            perk_charlatan = @{ buff_params = 'pbm+0.1' }
            perk_balanced_diet = @{ buff_params = 'xvi*1.1,srg*1.1' }
            perk_contemplative = @{ buff_params = 'dig%0.75,exh%0.50' }
            perk_revenant = @{ buff_params = 'health+0.05/s' }
            perk_enhancing_mixture = @{ buff_params = 'eph+10' }
            item_one_hand_longsword = @{ buff_params = 'wac*1.2,asp-0.3' }
            perk_they_will_never_know = @{ buff_params = 'uva=1, uab*1.33' }
            perk_trustworthy_partner = @{ buff_params = 'sks+0.5' }
            perk_eagle_eye = @{ buff_params = 'ptw*0.5' }
            perk_one_shot_at_glory = @{ buff_params = 'rat*1.3'; duration = '16' }
            perk_kaminka = @{ buff_params = 'ser*1.2' }
            perk_sedlar_thievery = @{ buff_params = 'thievery+0' }
            perk_memorable = @{ buff_params = 'grm*1.1,rpd*0.8,rpr*0.8,rpa*0.8' }
        }
        foreach ($name in $buffs.Keys) {
            Edit-TableRow $context 'rpg/buff' 'rpg/buff__perk' "@buff_name='$name'" $buffs[$name]
        }
        Edit-TableRow $context 'rpg/buff' 'rpg/buff' "@buff_name='perk_flower_power'" @{ buff_params = 'xsp*1.1' }
        Edit-TableRow $context 'rpg/buff' 'rpg/buff' "@buff_name='perk_seven_league_boots'" @{ buff_params = 'StaminaSprint*0.9' }

        Add-KcrAlchemyPatches -Context $context
        Add-KcrServicesPatches -Context $context

        # The duel already applies a dedicated buff in each mode. Reuse the Hardcore stats in Normal.
        $gameBuffs = Get-TableSource $context 'rpg/buff'
        $hardcoreDuel = $gameBuffs.SelectSingleNode("//buff[@buff_name='quest_utokNaNebakov_zizkaHardcoreMode']")
        if (-not $hardcoreDuel -or -not $hardcoreDuel.GetAttribute('buff_params')) {
            throw 'Missing Hardcore stats for the Zizka duel.'
        }
        Edit-TableRow $context 'rpg/buff' 'rpg/buff' "@buff_name='quest_utokNaNebakov_zizkaLowerStats'" @{
            buff_params = $hardcoreDuel.GetAttribute('buff_params')
        }

        # Explorer: replace the vanilla discovery perk with the concept-graph driven version.
        Edit-TableRow $context 'rpg/buff' 'rpg/buff' "@buff_name='perk_discoverer'" @{ implementation = 'Cpp:Void' }
        Add-TableRow $context 'rpg/perk_script' 'perk_script' ([ordered]@{
            perk_editor_name = 'KCR_Explorer'; perk_id = $id.explorer
        })
        $buffTags = Get-TableSource $context 'rpg/buff_ai_tag'
        if ($buffTags.SelectSingleNode("/database/*/buff_ai_tag[@buff_ai_tag_id='$($id.explorerBuffTag)']")) {
            throw "Explorer buff tag $($id.explorerBuffTag) conflicts with the game."
        }
        Add-TableRow $context 'rpg/buff_ai_tag' 'buff_ai_tag' ([ordered]@{
            buff_ai_tag_id = $id.explorerBuffTag; buff_ai_tag_name = 'kcr_exploration'
        })
        Add-TableRow $context 'rpg/buff' 'buff' ([ordered]@{
            buff_ai_tag_id = $id.explorerBuffTag; buff_class_id = '4'; buff_desc = 'kcr_exploration_desc'
            buff_exclusivity_id = '1'; buff_id = $id.explorerBuff; buff_lifetime_id = '0'
            buff_name = 'kcr_exploration'; buff_params = 'xpm*1.1'; buff_ui_name = 'perk_discoverer_name'
            buff_ui_type_id = '4'; buff_ui_visibility_id = '3'; duration = '86400'
            icon_id = 'perk_discoverer'; implementation = 'Cpp:WorldTimeTimed'; is_persistent = 'true'
        })

        Add-TableRow $context 'rpg/buff' 'buff' ([ordered]@{
            buff_id = $id.saddlerHorseBuff; buff_class_id = '4'; buff_exclusivity_id = '1'; buff_lifetime_id = '1'
            buff_name = 'kcr_saddler_horse_capacity'; buff_params = 'cap*1.2'; duration = '-1'
            icon_id = '0'; implementation = 'Cpp:Constant'; is_persistent = 'true'
        })
        Add-TableRow $context 'rpg/perk_buff' 'perk_buff' ([ordered]@{ buff_id = $id.saddlerHorseBuff; perk_id = $id.saddlerHorsePerk })
        Add-TableRow $context 'rpg/perk_companion' 'perk_companion' ([ordered]@{
            companion_type_id = '0'; forward_perk_id = $id.saddlerHorsePerk; perk_id = $id.saddler
        })
        Add-TableRow $context 'rpg/buff' 'buff' ([ordered]@{
            buff_id = $id.normalHorseBuff; buff_class_id = '4'; buff_exclusivity_id = '1'; buff_lifetime_id = '1'
            buff_name = 'kcr_normal_horse_capacity'; buff_params = 'cap*0.85'; duration = '-1'
            icon_id = '0'; implementation = 'Cpp:Constant'; is_persistent = 'true'
        })
        Add-TableRow $context 'rpg/perk_buff' 'perk_buff' ([ordered]@{ buff_id = $id.normalHorseBuff; perk_id = $id.normalHorsePerk })
        Add-TableRow $context 'rpg/perk_companion' 'perk_companion' ([ordered]@{
            companion_type_id = '0'; forward_perk_id = $id.normalHorsePerk; perk_id = $normalPerk
        })

        $reputation = Get-TableSource $context 'rpg/reputation_change'
        $minor = '^(crime_(trespass|sneak)_(individual|reported)|auto_(witness|faction)_crime_(trespass|sneak|disturbance|drawnWeapon))$'
        $penalties = [ordered]@{
            auto_hit_collision = '-0.02'
            crime_theft_individual = '-0.35'
            crime_theft_reported = '-0.21'
            auto_witness_crime_theft = '-0.14'
            auto_faction_crime_theft = '-0.14'
            crime_lockpick_individual = '-0.375'
            crime_lockpick_reported = '-0.375'
            auto_witness_crime_lockpick = '-0.125'
            auto_faction_crime_lockpick = '-0.125'
            crime_assault_individual = '-0.40'
            crime_assault_reported = '-0.40'
            auto_witness_crime_assault = '-0.35'
            auto_faction_crime_assault = '-0.20'
            auto_witness_crime_assaultByDog = '-0.35'
            auto_faction_crime_assaultByDog = '-0.20'
            crime_murder_individual = '-0.90'
            auto_witness_crime_murder = '-0.675'
            auto_faction_crime_murder = '-0.45'
            auto_witness_crime_murderByDog = '-0.45'
            auto_faction_crime_murderByDog = '-0.225'
            pickpocket_fail = '-0.25'
            auto_witness_crime_pickpocket = '-0.35'
            auto_faction_crime_pickpocket = '-0.20'
            auto_witness_crime_kettlePoisoning = '-0.30'
            auto_faction_crime_kettlePoisoning = '-0.15'
            auto_witness_crime_corpseViolation = '-0.45'
            auto_faction_crime_corpseViolation = '-0.225'
            auto_witness_crime_horseTheft = '-0.20'
            auto_faction_crime_horseTheft = '-0.10'
            auto_witness_crime_graveRobbing = '-0.20'
            auto_faction_crime_graveRobbing = '-0.10'
        }

        # Native targets: 1 = NPC, 6 = faction and superfaction, 7 = NPC and both factions.
        # Exclude nearby factions from crime reports and keep ordinary hit reactions personal.
        # Bandit hit reactions retain their faction targets and hostility flags.
        $crimeRows = @($reputation.SelectNodes('/database/*/reputation_change') | Where-Object {
            $_.GetAttribute('name') -match '^(crime_.*_(individual|reported)$|auto_hit_|auto_(witness|faction)_crime_|pickpocket_fail$)' -and
                [decimal]::Parse($_.GetAttribute('change'), $culture) -lt 0
        })
        $minorCount = 0
        $penaltyCount = 0
        foreach ($row in $crimeRows) {
            $name = $row.GetAttribute('name')
            switch -Regex ($name) {
                '^auto_hit_.*_bandit$' { $target = '7'; break }
                '^auto_hit_' { $target = '1'; break }
                '^(crime_.*_reported$|auto_faction_crime_)' { $target = '6'; break }
                default { $target = '7' }
            }
            $attributes = @{ reputation_change_target_id = $target }
            if ($name -match $minor) {
                $loss = [decimal]::Parse($row.GetAttribute('change'), $culture) * 0.5d
                $attributes.change = $loss.ToString($culture)
                $minorCount++
            } elseif ($penalties.Contains($name)) {
                $attributes.change = $penalties[$name]
                $penaltyCount++
            }
            $rowId = $row.GetAttribute('reputation_change_id')
            Edit-TableRow $context 'rpg/reputation_change' 'rpg/reputation_change' "@reputation_change_id='$rowId'" $attributes
        }
        if ($minorCount -ne 12 -or $penaltyCount -ne $penalties.Count) {
            throw "Missing reputation entries: $minorCount/12 minor, $penaltyCount/$($penalties.Count) tuned penalties."
        }

        # Other direct combat and routine social reactions use separate reputation events.
        foreach ($name in 'death', 'hit_melee_weak_noChangeHostility', 'hit_melee_medium_noChangeHostility',
                         'hit_melee_strong_noChangeHostility', 'hit_melee_brutal_noChangeHostility',
                         'greeting_increase', 'greeting_decrease') {
            Edit-TableRow $context 'rpg/reputation_change' 'rpg/reputation_change' "@name='$name'" @{
                reputation_change_target_id = '1'
            }
        }
        foreach ($name in 'shop_transaction', 'haggle_tip', 'haggle_fail',
                         'persuade_success', 'persuade_fail', 'impress_success', 'impress_fail',
                         'threaten_success', 'threaten_fail', 'might_success', 'might_fail',
                         'dominate_success', 'dominate_fail', 'coerce_success', 'coerce_fail',
                         'general_skillcheck_success', 'general_skillcheck_fail',
                         'auto_confrontationDialog_run', 'auto_confrontationDialog_run_bandit') {
            Edit-TableRow $context 'rpg/reputation_change' 'rpg/reputation_change' "@name='$name'" @{
                reputation_change_target_id = '7'
            }
        }
    } finally {
        $archive.Dispose()
    }

    return [pscustomobject]@{
        Patches = $context.Patches
        Ids     = $script:Ids
    }
}
