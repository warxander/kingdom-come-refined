# Rest and mentorship.
# The numeric AI tags and IDs are shared with services_graphs.py and kcr_services.lua.
function Add-KcrServicesPatches {
    param([System.Collections.IDictionary]$Context)

    $tagNames = [ordered]@{
        24 = 'sleep'; 25 = 'bed_high'; 26 = 'bed_exceptional'; 27 = 'rest_session'; 28 = 'rest_timer'
        31 = 'mentorship'; 38 = 'known_mentor'; 39 = 'mentor_profile_bit_0'; 40 = 'mentor_profile_bit_1'
        41 = 'mentor_profile_bit_2'; 42 = 'mentor_profile_bit_3'; 43 = 'mentor_profile_bit_4'; 44 = 'mentor_profile_bit_5'
    }
    $vanillaTags = Get-TableSource $Context 'rpg/buff_ai_tag'
    foreach ($entry in $tagNames.GetEnumerator()) {
        $tag = $entry.Key
        if ($vanillaTags.SelectSingleNode("//buff_ai_tag[@buff_ai_tag_id='$tag']")) {
            throw "Service buff tag $tag conflicts with the game."
        }
        Add-TableRow $Context 'rpg/buff_ai_tag' 'buff_ai_tag' ([ordered]@{
            buff_ai_tag_id = "$tag"; buff_ai_tag_name = "kcr_$($entry.Value)"
        })
    }
    # Script contexts expose engine-owned buff state to the retail Lua API.
    $contexts = @('kcr_normal_henry', 'kcr_mentorship')
    $contexts += @(0..5 | ForEach-Object { "kcr_mentor_bit_$_" })
    foreach ($name in $contexts) {
        Add-TableRow $Context 'ai/ScriptContext' 'ScriptContextDatabaseNode' ([ordered]@{
            Name = $name; Class = 'Entity'
        })
    }

    Edit-TableRow $Context 'rpg/buff' 'rpg/buff' "@buff_name='sleep'" @{ buff_ai_tag_id = '24' }
    Edit-TableRow $Context 'rpg/buff' 'rpg/buff' "@buff_name='well_rested'" @{
        buff_params = 'srg*1.1'; duration = '86400'; implementation = 'Cpp:WorldTimeTimed'
        buff_ui_visibility_id = '3'; icon_id = 'dlc2_bed_sleep'
    }
    # The universal rest system awards the same effect to the forge bed.
    Edit-TableRow $Context 'rpg/buff' 'rpg/buff__dlc2_beds' "@buff_name='dlc2_bed_sleep_well_rested'" @{
        buff_params = $null; buff_ui_visibility_id = '0'; buff_hc_mode_ui_visibility_id = '0'
        implementation = 'Cpp:Void'
    }
    $definitions = @(
        @{ number = 1; name = 'bed_high'; tag = 25 },
        @{ number = 2; name = 'bed_exceptional'; tag = 26 },
        @{ number = 3; name = 'rest_session'; tag = 27 },
        @{ number = 4; name = 'rest_timer_high'; tag = 28; duration = 21600 },
        @{ number = 5; name = 'rest_timer_exceptional'; tag = 28; duration = 14400 }
    )
    foreach ($definition in $definitions) {
        $timed = $definition.ContainsKey('duration')
        $number = $definition.number.ToString('D2')
        Add-TableRow $Context 'rpg/buff' 'buff' ([ordered]@{
            buff_id = "b6138ea1-c1d0-45fc-9a20-67a308aa00$number"
            buff_name = "kcr_$($definition.name)"; buff_ai_tag_id = "$($definition.tag)"
            buff_class_id = '15'; buff_exclusivity_id = '1'; buff_lifetime_id = '0'
            buff_ui_visibility_id = '0'; icon_id = '0'; is_persistent = 'false'
            duration = $(if ($timed) { "$($definition.duration)" } else { '-1' })
            implementation = $(if ($timed) { 'Cpp:WorldTimeTimed' } else { 'Cpp:Constant' })
        })
    }
    # The profile-specific mentorship buffs are derived from skill_teacher.xml
    # by the same build stage that creates their dialogue and localization.
    foreach ($bit in 0..5) {
        $number = 21 + $bit
        Add-TableRow $Context 'rpg/buff' 'buff' ([ordered]@{
            buff_id = "b6138ea1-c1d0-45fc-9a20-67a308aa00$number"; buff_ai_tag_id = "$(39 + $bit)"
            buff_name = "kcr_mentor_profile_bit_$bit"; buff_class_id = '15'; buff_exclusivity_id = '1'
            buff_lifetime_id = '0'; buff_ui_visibility_id = '0'; icon_id = '0'; duration = '-1'
            implementation = 'Cpp:Constant'; is_persistent = 'false'
        })
        $number = 30 + $bit
        Add-TableRow $Context 'rpg/buff' 'buff' ([ordered]@{
            buff_id = "b6138ea1-c1d0-45fc-9a20-67a308aa00$number"; buff_ai_tag_id = "$(39 + $bit)"
            buff_name = "kcr_mentorship_skill_profile_bit_$bit"; buff_class_id = '15'
            buff_exclusivity_id = '1'; buff_lifetime_id = '1'; buff_ui_visibility_id = '0'
            icon_id = '0'; duration = '86400'; implementation = 'Cpp:WorldTimeTimed'; is_persistent = 'true'
        })
    }
    Add-TableRow $Context 'rpg/buff' 'buff' ([ordered]@{
        buff_id = 'b6138ea1-c1d0-45fc-9a20-67a308aa0020'; buff_ai_tag_id = '38'
        buff_name = 'kcr_known_mentor'; buff_class_id = '15'; buff_exclusivity_id = '1'
        buff_lifetime_id = '1'; buff_ui_visibility_id = '0'; icon_id = '0'; duration = '-1'
        implementation = 'Cpp:Constant'; is_persistent = 'true'
    })
}

function Add-KcrRestHooks {
    param([xml]$Switch)
    $init = Get-XmlNode $Switch '//SubtreeDecorator/Init[AddLink[@To="$b_lastUsedBed"]]'
    $decorator = $init.ParentNode
    $cleanup = Get-XmlNode $decorator 'Cleanup'
    foreach ($part in @($init, $cleanup)) {
        $sequence = $Switch.CreateElement('Sequence')
        $sequence.SetAttribute('saveVersion', '2')
        [void]$sequence.AppendChild($part.FirstChild)
        [void]$part.AppendChild($sequence)
        if ($part.LocalName -eq 'Init') {
            Add-DefeatTreeFragment $Switch $sequence '<ExecuteLua code="if KcrServices then pcall(KcrServices.setBed, data.b_lastUsedBed) end" />'
        } else {
            Add-DefeatTreeFragment $Switch $sequence '<ExecuteLua code="if KcrServices then pcall(KcrServices.clearBed) end" />'
        }
    }
}
