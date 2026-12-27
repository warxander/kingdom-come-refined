-- Force Open is offered alongside the native lockpicking action.
local forceOpen = { sounds = {} }
KcrForceOpen = forceOpen

local tiers = {
    { difficulty = 0.2, strength = 10, nextStrength = 15, stamina = 0.40, reason = "kcr_force_open_strength_10" },
    { difficulty = 0.4, strength = 15, nextStrength = 22, stamina = 0.55, reason = "kcr_force_open_strength_15" },
    { difficulty = 0.6, strength = 22, nextStrength = 30, stamina = 0.70, reason = "kcr_force_open_strength_22" },
}

local function isTrue(value)
    return value == true or value == 1
end

local function isHenry(user)
    if not player or not user or user.id ~= player.id or not user.soul then return false end
    local name = tostring(user.soul:GetNameStringId()):gsub("^@", ""):lower()
    return name == "26" or name == "char_26" or name == "char_26_uiname"
        or user:GetName():lower() == "player_henry"
        or isTrue(user.soul:HasScriptContext("kcr_normal_henry"))
end

local function logError(reason)
    if not forceOpen.reportedError then
        forceOpen.reportedError = true
        System.LogAlways("[KingdomComeRefined] Force Open: " .. tostring(reason))
    end
end

local function getTier(difficulty)
    if type(difficulty) ~= "number" or difficulty < 0 then return nil end
    for _, tier in ipairs(tiers) do
        if difficulty < tier.difficulty then return tier end
    end
end

-- Rely on the vanilla interaction checks (including quest overrides and lock side).
-- The primary Use action is free on a pickable locked object without the key.
local function availableTier(target, user, actions)
    if not isHenry(user) or not isTrue(target.bLocked) or not target.this or not target.this.id
        or not target.lockBase then return nil end
    if isTrue(user.soul:IsInTenseCircumstance()) or isTrue(user.soul:IsInCombatDanger()) then return nil end

    local properties = target.Properties
    local lock = properties.Lock
    if not lock or not isTrue(lock.bCanLockPick) then return nil end
    if properties.Script and isTrue(properties.Script.bTutorial) then return nil end
    if isTrue(target.bOpenAfterUnlock) then return nil end
    if lock.guidItemClassId and lock.guidItemClassId ~= "" and lock.bCanUnlockWithDynamicKey == false then
        return nil
    end

    local nativeLockpick = nil
    for _, action in ipairs(actions) do
        if action.action == "use" and action.func ~= forceOpen.attempt then
            return nil
        end
        if action.interactionName ~= nil
            and (action.interactionName == inr_doorLockpick or action.interactionName == inr_stashLockpick) then
            if action.func ~= forceOpen.attempt and (action.enabled == nil or isTrue(action.enabled)) then
                nativeLockpick = action
            end
        end
    end
    if not nativeLockpick then return nil end

    return getTier(target:GetLockDifficulty()), nativeLockpick
end

local function attemptValues(user, tier)
    local strength = user.soul:GetStatLevel("str")
    local maxStamina = user.soul:GetDerivedStat("mst")
    local stamina = user.soul:GetState("stamina")
    if type(strength) ~= "number" or type(maxStamina) ~= "number" or maxStamina <= 0
        or type(stamina) ~= "number" then return nil end

    local progress = math.max(0, math.min(1, (strength - tier.strength) / (tier.nextStrength - tier.strength)))
    return {
        strength = strength,
        stamina = stamina,
        cost = maxStamina * tier.stamina,
        chance = 0.50 + 0.40 * progress,
    }
end

local function addAction(target, user, firstFast, actions)
    local tier, lockpick = availableTier(target, user, actions)
    if not tier then return end
    local values = attemptValues(user, tier)
    if not values then return end

    local enoughStrength = values.strength >= tier.strength
    local enoughStamina = values.stamina >= values.cost
    local action = Action():hint("@ui_kcr_force_open"):action("use"):hintType(AHT_PRESS)
        :enabled(enoughStrength and enoughStamina):func(forceOpen.attempt):interaction(lockpick.interactionName)
    if not enoughStrength then
        action:reason("@" .. tier.reason)
    elseif not enoughStamina then
        action:reason("@kcr_force_open_stamina")
    end
    AddInteractorAction(actions, firstFast, action)
end

function forceOpen.addAction(target, user, firstFast, actions)
    local ok, reason = pcall(addAction, target, user, firstFast, actions)
    if not ok then logError(reason) end
end

-- Emit an ordinary loud door sound at the lock. The native NPC sound handler
-- resolves our short-lived record to the real lock and uses its existing
-- lockpicking witness and ownership checks.
local function emitSound(target)
    local pos = target:GetWorldPos()
    local sound = {
        lock = target.this.id,
        entity = target.id,
        position = { x = pos.x, y = pos.y, z = pos.z + 0.5 },
    }
    table.insert(forceOpen.sounds, sound)
    Script.SetTimer(3000, function()
        for index, entry in ipairs(forceOpen.sounds) do
            if entry == sound then
                table.remove(forceOpen.sounds, index)
                return
            end
        end
    end)
    XGenAIModule.ProduceSound(enum_sound.door, sound.position, 5)
end

local function selectSoundLock(data)
    local position = data.kcrForcePosition
    if not position then return false end
    for index = #forceOpen.sounds, 1, -1 do
        local sound = forceOpen.sounds[index]
        local dx = position.x - sound.position.x
        local dy = position.y - sound.position.y
        local dz = position.z - sound.position.z
        if dx * dx + dy * dy + dz * dz <= 0.25 and System.GetEntity(sound.entity) then
            data.kcrForceLock = sound.lock
            return true
        end
    end
    return false
end

function forceOpen.selectSoundLock(data)
    local ok, result = pcall(selectSoundLock, data)
    if not ok then logError(result) end
    return ok and result or false
end

local function attempt(target, user)
    if not isHenry(user) then return end
    local tier = availableTier(target, user, target:GetActions(user, false))
    if not tier then return end
    local values = attemptValues(user, tier)
    if not values or values.strength < tier.strength or values.stamina < values.cost then return end

    user.soul:SetState("stamina", math.max(0, values.stamina - values.cost))
    local success = math.random() < values.chance
    emitSound(target)
    AudioUtils.PlayAudioTrigger(target, success and "f_ge_door_kicked_open" or "f_ge_door_kick")
    if success then
        target:Unlock()
        -- The lock discovery notification is independent of the actual minigame.
        if target.lockBase.ReportLockpicked then
            local ok, reason = pcall(function() target.lockBase:ReportLockpicked() end)
            if not ok then logError(reason) end
        end
        Game.SendInfoText("@kcr_force_open_success")
    else
        Game.SendInfoText("@kcr_force_open_failure")
    end
    target.bUseableMsgChanged = 1
end

function forceOpen.attempt(target, user, slot)
    local ok, reason = pcall(attempt, target, user)
    if not ok then logError(reason) end
end

function forceOpen:OnGameplayEnded()
    self.sounds = {}
end

UIAction.RegisterEventSystemListener(forceOpen, "", "OnGameplayEnded", "OnGameplayEnded")
UIAction.RegisterEventSystemListener(forceOpen, "", "OnGameplayStarted", "OnGameplayEnded")
UIAction.RegisterEventSystemListener(forceOpen, "", "OnLoadingComplete", "OnGameplayEnded")
