# Durations use seconds in the original effect's timer type.

function Add-KcrAlchemyPatches {
    param([Parameter(Mandatory)][System.Collections.IDictionary]$Context)

    $effects = [ordered]@{
        'rpg/buff__alchemy' = [ordered]@{
            potion_bard = @{ buff_params = 'alp+1,speech+1,xpm*1.03' }
            potion_bard_2 = @{ buff_params = 'alp+1,speech+2,rdq>1,xpm*1.06' }
            potion_bard_3 = @{ buff_params = 'alp+1,speech+3,rdq>1,xpm*1.09' }
            potion_bard_4 = @{ buff_params = 'alp+1,speech+5,rdq>1,xpm*1.15' }
            potion_artemisia = @{ buff_params = 'alp+1,strength+3'; duration = '60' }
            potion_artemisia_2 = @{ buff_params = 'alp+1,strength+3,wac*0.9,sls*0.9'; duration = '90' }
            potion_artemisia_3 = @{ buff_params = 'alp+1,strength+3,wac*0.85,sls*0.85'; duration = '120' }
            potion_artemisia_4 = @{ buff_params = 'alp+1,strength+3,wac*0.75,sls*0.75'; duration = '180' }
            potion_bowmans_brew = @{ buff_params = 'alp+1,marksmanship+3'; duration = '120' }
            potion_bowmans_brew_2 = @{ buff_params = 'alp+1,marksmanship+3,ard*0.9'; duration = '180' }
            potion_bowmans_brew_3 = @{ buff_params = 'alp+1,marksmanship+3,ard*0.8'; duration = '240' }
            potion_bowmans_brew_4 = @{ buff_params = 'alp+1,marksmanship+3,ard*0.7'; duration = '300' }
            potion_embrocation = @{ buff_params = 'alp+1,agility+3'; duration = '90' }
            potion_embrocation_2 = @{ buff_params = 'alp+1,agility+3,StaminaSprint*0.9'; duration = '120' }
            potion_embrocation_3 = @{ buff_params = 'alp+1,agility+3,StaminaSprint*0.85'; duration = '150' }
            potion_embrocation_4 = @{ buff_params = 'alp+1,agility+3,StaminaSprint*0.75'; duration = '180' }
            potion_stamina = @{ buff_params = 'alp+1,mst*1.1'; duration = '60' }
            potion_stamina_2 = @{ buff_params = 'alp+1,mst*1.15'; duration = '90' }
            potion_stamina_3 = @{ buff_params = 'alp+1,mst*1.2,srg*1.1'; duration = '120' }
            potion_stamina_4 = @{ buff_params = 'alp+1,mst*1.3,srg*1.15'; duration = '180' }
            potion_aqua_vitalis = @{ buff_params = 'alp+1,hlh*0.9,slh*0.9,fdm-0.05'; duration = '60' }
            potion_aqua_vitalis_2 = @{ buff_params = 'alp+1,hlh*0.85,slh*0.85,ibi*1.1,fdm-0.1'; duration = '90' }
            potion_aqua_vitalis_3 = @{ buff_params = 'alp+1,hlh*0.8,slh*0.8,ibi*1.15,fdm-0.15'; duration = '120' }
            potion_aqua_vitalis_4 = @{ buff_params = 'alp+1,hlh*0.7,slh*0.7,ibi*1.2,fdm-0.2'; duration = '180' }
            potion_painkiller = @{ buff_params = 'alp+1,ies=1,rst%1.15'; duration = '60' }
            potion_painkiller_2 = @{ buff_params = 'alp+1,ies=1,rst%1.25'; duration = '90' }
            potion_painkiller_3 = @{ buff_params = 'alp+1,ies=1,rst%1.35'; duration = '120' }
            potion_painkiller_4 = @{ buff_params = 'alp+1,ies=1,rst%1.5'; duration = '180' }
            potion_padfoot = @{ buff_params = 'alp+1,thievery+1,craftsmanship+1'; duration = '1800' }
            potion_padfoot_2 = @{ buff_params = 'alp+1,thievery+2,craftsmanship+2'; duration = '2400' }
            potion_padfoot_3 = @{ buff_params = 'alp+1,thievery+3,craftsmanship+3'; duration = '3000' }
            potion_padfoot_4 = @{ buff_params = 'alp+1,thievery+5,craftsmanship+5'; duration = '3600' }
            potion_aesop = @{ buff_params = 'alp+1,horse_riding+1,houndmaster+1;ors*0.95'; duration = '1800' }
            potion_aesop_2 = @{ buff_params = 'alp+1,horse_riding+2,houndmaster+2;ors*0.9'; duration = '2700' }
            potion_aesop_3 = @{ buff_params = 'alp+1,horse_riding+3,houndmaster+3;ors*0.85'; duration = '3000' }
            potion_aesop_4 = @{ buff_params = 'alp+1,horse_riding+5,houndmaster+5;ors*0.8'; duration = '3600' }
            potion_antiInflammatoryPotion = @{ buff_params = 'alp+1,agility+1,strength+1'; duration = '1800' }
            potion_antiInflammatoryPotion_2 = @{ buff_params = 'alp+1,agility+2,strength+2'; duration = '2400' }
            potion_antiInflammatoryPotion_3 = @{ buff_params = 'alp+1,agility+2,strength+2,xag*1.05,xst*1.05'; duration = '3000' }
            potion_antiInflammatoryPotion_4 = @{ buff_params = 'alp+1,agility+3,strength+3,xag*1.15,xst*1.15'; duration = '3600' }
            potion_maliruvLek_potion = @{ buff_params = 'health+50/t,vitality+3'; duration = '180' }
            potion_maliruvLek_potion_2 = @{ buff_params = 'health+50/t,vitality+3'; duration = '180' }
            potion_maliruvLek_potion_3 = @{ buff_params = 'health+75/t,vitality+3'; duration = '180' }
            potion_maliruvLek_potion_4 = @{ buff_params = 'health+75/t,vitality+3,slh*0.9'; duration = '180' }
            potion_antiPlaguePotion = @{ buff_params = 'alp+1,vitality+3,psp*1.1'; duration = '60' }
            potion_antiPlaguePotion_2 = @{ buff_params = 'alp+1,vitality+3,psp*1.2'; duration = '90' }
            potion_antiPlaguePotion_3 = @{ buff_params = 'alp+1,vitality+3,xvi*1.08,psp*1.3'; duration = '120' }
            potion_antiPlaguePotion_4 = @{ buff_params = 'alp+1,vitality+3,xvi*1.15,psp*1.4'; duration = '180' }
            potion_savegame_2 = @{ buff_params = 'alp+1,health+10' }
            potion_savegame_3 = @{ buff_params = 'alp+1,health+20' }
            potion_savegame_4 = @{ buff_params = 'alp+1,health+30' }
            potion_insomia = @{
                buff_params = 'alp+1,exh*0.97'; duration = '1800'
                buff_ui_name = 'ui_nm_potion_insomnia'; buff_desc = 'ui_in_potion_insomnia'
                slot_buff_ui_name = 'ui_nm_potion_insomnia'
            }
            potion_insomia_2 = @{
                buff_params = 'alp+1,exh*0.96'; duration = '2700'
                buff_ui_name = 'ui_nm_potion_insomnia_medium'; buff_desc = 'ui_in_potion_insomnia_medium'
                slot_buff_ui_name = 'ui_nm_potion_insomnia_medium'
            }
            potion_insomia_3 = @{ buff_params = 'alp+1,exh*0.95'; duration = '3600' }
            potion_insomia_4 = @{ buff_params = 'alp+1,exh*0.9'; duration = '5400' }
            # Twenty real minutes cover five hours at the normal 15:1 world time ratio.
            potion_nighthawk = @{ buff_params = 'alp+1,vision*1.05,owl+1'; duration = '1200' }
            potion_nighthawk_2 = @{ buff_params = 'alp+1,vision*1.1,owl+1,exh*0.95,rms*1.02'; duration = '1200' }
            potion_nighthawk_3 = @{ buff_params = 'alp+1,vision*1.15,owl+1,exh*0.92,rms*1.03'; duration = '1200' }
            potion_nighthawk_4 = @{ buff_params = 'alp+1,vision*1.2,owl+1,exh*0.9,rms*1.05'; duration = '1200' }
            potion_chamomile_decoction = @{ buff_params = 'alp+1,shr*1.05'; duration = '2880' }
            potion_chamomile_decoction_2 = @{ buff_params = 'alp+1,shr*1.1'; duration = '3600' }
            potion_chamomile_decoction_3 = @{ buff_params = 'alp+1,shr*1.15,ser*1.1'; duration = '4500' }
            potion_chamomile_decoction_4 = @{ buff_params = 'alp+1,shr*1.2,ser*1.15'; duration = '5400' }
            potion_antidote = @{ buff_params = 'hunger-10'; duration = '20' }
            potion_antidote_2 = @{ buff_params = 'alp+1,hunger-15,vitality+1'; duration = '1800' }
            potion_antidote_3 = @{ buff_params = 'alp+1,hunger-20,pim=1,vitality+2'; duration = '2700' }
            potion_antidote_4 = @{ buff_params = 'alp+1,hunger-25,pim=1,vitality+3'; duration = '3600' }
            potion_hair_o_dog = @{ buff_params = 'alp+1,apa+0.04'; duration = '30' }
            potion_hair_o_dog_2 = @{ buff_params = 'alp+1,apa+0.06,hod=0'; duration = '30' }
            potion_hair_o_dog_3 = @{ buff_params = 'alp+1,apa+0.1,hod=0'; duration = '60' }
            potion_hair_o_dog_4 = @{ buff_params = 'alp+1,apa+0.2,hod=0,ald=0'; duration = '1800' }
            weapon_bane = @{ buff_params = 'poi=1,health-35/t'; duration = '60' }
            # Preserve the original drinking buff for the three quest-specific poison items.
            potion_bane = @{ buff_params = 'poi=1,health-35/t'; duration = '60'; buff_id = '499e34a0-9d45-49b2-9d02-60a18f9a257b'; buff_name = 'kcr_bane_weak_drink'; buff_desc = 'kcr_bane_weak_desc' }
            weapon_bane_2 = @{ buff_params = 'alp+1,poi=1,health-50/t'; duration = '50' }
            potion_bane_2 = @{ buff_params = 'alp+1,poi=1,health-50/t'; duration = '50' }
            weapon_bane_3 = @{ buff_params = 'alp+1,poi=1,health-65/t'; duration = '40' }
            potion_bane_3 = @{ buff_params = 'alp+1,poi=1,health-65/t'; duration = '40' }
            weapon_bane_4 = @{ buff_params = 'alp+1,poi=1,health-80/t'; duration = '30' }
            potion_bane_4 = @{ buff_params = 'alp+1,poi=1,health-80/t'; duration = '30' }
            perfume_morovyOblek_aetherOil = @{ buff_params = 'charisma-3,vitality+1;charisma-5'; duration = '1800' }
            perfume_morovyOblek_aetherOil_2 = @{ buff_params = 'charisma-2,vitality+2;charisma-5'; duration = '2700' }
            perfume_morovyOblek_aetherOil_3 = @{ buff_params = 'charisma-1,vitality+3;charisma-5'; duration = '4500' }
            perfume_morovyOblek_aetherOil_4 = @{ buff_params = 'vitality+4;charisma-5'; duration = '5400' }
        }
        'rpg/buff' = [ordered]@{
            perfume_shortStrong = @{ buff_params = 'charisma+2;charisma-7'; duration = '1800' }
            perfume_shortStrong_2 = @{ buff_params = 'charisma+3;charisma-7'; duration = '2100' }
            perfume_shortStrong_3 = @{ buff_params = 'charisma+4;charisma-7'; duration = '2400' }
            perfume_shortStrong_4 = @{ buff_params = 'charisma+5;charisma-7'; duration = '2700' }
            perfume_longWeak = @{ buff_params = 'charisma+1;charisma-5'; duration = '2100' }
            perfume_longWeak_2 = @{ buff_params = 'charisma+2;charisma-5'; duration = '2700' }
            perfume_longWeak_3 = @{ buff_params = 'charisma+3;charisma-5'; duration = '3000' }
            perfume_longWeak_4 = @{ buff_params = 'charisma+4;charisma-5'; duration = '3600' }
        }
    }
    foreach ($part in $effects.Keys) {
        foreach ($name in $effects[$part].Keys) {
            Edit-TableRow $Context 'rpg/buff' $part "@buff_name='$name'" $effects[$part][$name]
        }
    }

    # Use the existing potion category, including quest and DLC potions.
    # Keep negative resource effects and Health benefits intact.
    $specialItems = @{
        potion_antidote = @{ NutritionBenefit = '-10' }
        potion_antidote_medium = @{ NutritionBenefit = '-15' }
        potion_antidote_best = @{ NutritionBenefit = '-25' }
        potion_insomnia = @{ BuffDefinitionId = 'e3a88c22-4058-4bf2-9000-043fff49f332' }
        potion_insomnia_medium = @{ BuffDefinitionId = '7b37ac9b-840f-40d2-8397-b62313d2239e' }
        potion_saviourSchnapps = @{ AlcoholContent = '12' }
        potion_saviourSchnapps_medium = @{ AlcoholContent = '10' }
        potion_saviourSchnapps_high = @{ AlcoholContent = '8' }
        potion_saviourSchnapps_best = @{ AlcoholContent = '6' }
    }
    $combatPotions = @(
        'potion_artemisia', 'potion_bowmanBrew', 'potion_embrocation', 'potion_stamina',
        'potion_aquaVitalis', 'potion_painkiller', 'potion_antiPlaguePotion', 'maliruvLek_potion'
    )
    $alcoholByQuality = [ordered]@{ '' = '12'; '_medium' = '10'; '_high' = '8'; '_best' = '6' }
    foreach ($potion in $combatPotions) {
        foreach ($quality in $alcoholByQuality.GetEnumerator()) {
            $specialItems["$potion$($quality.Key)"] = @{ AlcoholContent = $quality.Value }
        }
    }
    $foodTypes = Get-TableSource $Context 'item/food_type'
    $potionType = $foodTypes.SelectSingleNode("//food_type[@food_type_name='potion']").GetAttribute('food_type_id')
    $culture = [Globalization.CultureInfo]::InvariantCulture
    $patchedSpecialItems = [Collections.Generic.HashSet[string]]::new()
    foreach ($entry in $Context.Archive.Entries) {
        if ($entry.FullName -notmatch '^Libs/Tables/(item/item(?:__[^/]+)?)\.xml$') { continue }
        $part = $Matches[1]
        $source = Get-TableSource $Context $part
        foreach ($item in $source.SelectNodes("/database/*/Food[@Type='$potionType']")) {
            $attributes = @{}
            foreach ($attribute in 'RefreshBenefit', 'NutritionBenefit') {
                if ($item.HasAttribute($attribute) -and [double]::Parse($item.GetAttribute($attribute), $culture) -gt 0) {
                    $attributes[$attribute] = '0'
                }
            }
            $name = $item.GetAttribute('Name')
            if ($specialItems.ContainsKey($name)) {
                foreach ($attribute in $specialItems[$name].Keys) {
                    $attributes[$attribute] = $specialItems[$name][$attribute]
                }
                [void]$patchedSpecialItems.Add($name)
            }
            if ($attributes.Count -gt 0) {
                Edit-TableRow $Context 'item/item' $part "@Id='$($item.GetAttribute('Id'))'" $attributes
            }
        }
    }
    if ($patchedSpecialItems.Count -ne $specialItems.Count) { throw 'Missing a specially balanced potion.' }

    # Keep the separate drinking Bane effect linked to the regular poison.
    Edit-TableRow $Context 'item/item' 'item/item' "@Id='42e54d97-6e63-4e50-a09d-325ef4dd2286'" @{
        BuffDefinitionId = '499e34a0-9d45-49b2-9d02-60a18f9a257b'
    }
}
