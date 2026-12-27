local normalBalance = "3dd7d032-c671-4c06-8b4a-c7512df59569"
local hardcoreMode = "1e53b07d-8012-44b1-ace6-3504558f04aa"
local lifesaver = "e2c65107-48dc-451b-b3b4-cbdc3a1b869c"
local heightenedScent = "236731d4-7db7-41da-bf30-ef1603be0f42"

-- The retail game runs only Scripts/Mods/<modid>.lua automatically.
Script.ReloadScript("Scripts/Mods/kcr_services.lua")
Script.ReloadScript("Scripts/Mods/kcr_defeat.lua")
Script.ReloadScript("Scripts/Mods/kcr_force_open.lua")
Script.ReloadScript("Scripts/Mods/kcr_routine.lua")

local startingPerks = {
    normalBalance,
    "4b2dab80-8126-4a01-b94b-02e6eaba7707", -- Numbskull (Normal)
    "3ea42b1b-4982-4733-9f9a-e13948957fb1", -- Shieldbreaker
    "99da9f60-09ec-436b-b436-8a696ee85d98", -- Keeping a Distance
}

local muttCommands = {
    "3707dd4a-4fe4-469a-a21c-c8f56173775e", -- Hunt!
    "9e55e361-2eff-4971-9be6-98f31b652927", -- Search!
    "faef0e75-4d45-4ad0-8f15-043e492dde48", -- Bark!
}

local function isTrue(value)
    return value == true or value == 1
end

local function hasPerk(soul, perk)
    return isTrue(soul:HasPerk(perk, false))
end

local function currentActor()
    if g_localActor and g_localActor.soul then return g_localActor end
    if player and player.soul then return player end
end

local function grantPerks(soul, perks)
    local granted = true
    for _, perk in ipairs(perks) do
        if not hasPerk(soul, perk) then
            soul:AddPerk(perk)
            granted = hasPerk(soul, perk) and granted
        end
    end
    return granted
end

local function isCharacter(entity, number, soulName)
    local key = entity.soul:GetNameStringId()
    if type(key) == "string" or type(key) == "number" then
        key = tostring(key):gsub("^@", ""):lower()
        if key == number or key == "char_" .. number or key == "char_" .. number .. "_uiname" then
            return true
        end
    end
    return entity:GetName():lower() == soulName
end

local function findMutt(actor)
    for _, entity in pairs(System.GetEntitiesInSphere(actor:GetWorldPos(), 12) or {}) do
        if entity.dog and entity.soul and entity.actor and entity.actor:GetHealth() > 0
            and isCharacter(entity, "667", "tvez_vorech") then
            return entity
        end
    end
end

local function hasThreat(actor, dog)
    for _, entity in pairs(System.GetEntitiesInSphere(dog:GetWorldPos(), 22) or {}) do
        if entity.id ~= actor.id and entity.id ~= dog.id and entity.actor
            and entity.actor:GetHealth() > 0
            and (isTrue(AI.Hostile(entity.id, actor.id))
                or isTrue(AI.IsPersonallyHostile(entity.id, actor.id))) then
            return true
        end
    end
    return false
end

local runtime = { generation = 0 }

local function update(runtimeState)
    local actor = currentActor()
    if not actor then return end
    if hasPerk(actor.soul, hardcoreMode)
        or not (isCharacter(actor, "26", "player_henry")
            or isTrue(actor.soul:HasScriptContext("kcr_normal_henry"))) then
        return
    end

    -- Retrofit normal playlines that were created before the mod was installed.
    if not runtimeState.startersGranted then
        runtimeState.startersGranted = grantPerks(actor.soul, startingPerks)
    end

    local hasMutt = hasPerk(actor.soul, lifesaver)
    if hasMutt and not runtimeState.commandsGranted then
        runtimeState.commandsGranted = grantPerks(actor.soul, muttCommands)
    end

    local dog
    if hasMutt and hasPerk(actor.soul, heightenedScent) and not isTrue(actor.soul:IsInCombatDanger()) then
        dog = findMutt(actor)
    end
    if not dog then
        runtimeState.warned = false
        return
    end
    if hasThreat(actor, dog) then
        if not runtimeState.warned then
            AudioUtils.PlayAudioTrigger(dog, "dog_comp_bark_soft")
            runtimeState.warned = true
        end
    else
        runtimeState.warned = false
    end
end

function runtime:OnGameplayStarted()
    self.generation = self.generation + 1
    local generation = self.generation
    local state = {}
    local function tick()
        if runtime.generation ~= generation then return end
        local ok, reason = pcall(update, state)
        if not ok and not state.reportedError then
            System.LogAlways("[KingdomComeRefined] " .. tostring(reason))
            state.reportedError = true
        end
        Script.SetTimer(1500, tick)
    end
    Script.SetTimer(1500, tick)
end

function runtime:OnGameplayEnded()
    self.generation = self.generation + 1
end

UIAction.RegisterEventSystemListener(runtime, "", "OnGameplayStarted", "OnGameplayStarted")
UIAction.RegisterEventSystemListener(runtime, "", "OnLoadingComplete", "OnGameplayStarted")
UIAction.RegisterEventSystemListener(runtime, "", "OnGameplayEnded", "OnGameplayEnded")
