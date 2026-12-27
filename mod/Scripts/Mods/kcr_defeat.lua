-- The build prepends the installed game's bandit, item and settlement data.
-- The player switch tree calls these functions on the game thread.
local defeat = { armed = false, ready = false, generation = 0 }
KcrDefeat = defeat

local normalPerk = "3dd7d032-c671-4c06-8b4a-c7512df59569"
local wakeBuff = "bd22f98a-e61f-4d83-b39c-79d1d85b6b91"
local knockoutBuff = "af197e82-54c1-44e4-a21c-21e83a8c273e"

local excludedContexts = {
    "combat_arrangedFight", "combat_inPracticeFight", "combat_fightInQuestSkirmish",
    "combat_leavePlayerUnconsciousAfterFight", "combat_killOnUnconsciousness",
    "crime_questMercy", "crime_questSurrender", "crime_isAuthority",
    "crime_preventKillingUnconsciousHostilePlayer", "tutorial_npcReadyForCombat",
    "crime_inCrimeDialog",
}

local function isTrue(value)
    return value == true or value == 1
end

local function log(message)
    System.LogAlways("[KCR Defeat] " .. message)
end

local function health()
    return player.soul:GetState("health")
end

local function hasExcludedContext(entity)
    for _, context in ipairs(excludedContexts) do
        if isTrue(entity.soul:HasScriptContext(context)) then return true end
    end
    return false
end

local function validHenry()
    if not player or not player.actor or not player.soul or not player.inventory
        or not player.human or isTrue(player.actor:IsDead())
        or not isTrue(player.soul:HasPerk(normalPerk, false)) then return false end
    local key = player.soul:GetNameStringId()
    if type(key) == "string" then
        key = key:gsub("^@", ""):lower()
        if key == "26" or key == "char_26_uiname" then return true end
    end
    return player:GetName():lower() == "player_henry"
end

local function distanceSquared(a, b)
    return (a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2
end

local function nearestSettlement(region, position)
    local nearest, distance
    for _, point in ipairs(kcrSettlements[region] or {}) do
        local d = distanceSquared(point, position)
        if not distance or d < distance then
            nearest, distance = point, d
        end
    end
    return nearest
end

local function removeProtection()
    if player and player.soul then
        player.soul:RemoveAllBuffsByGuid(kcrProtection)
    end
end

local function disarm()
    local wasArmed = defeat.armed or defeat.recovering
    defeat.armed = false
    defeat.attackers = nil
    defeat.lastHit = nil
    defeat.destination = nil
    defeat.knockoutRequested = nil
    defeat.knockoutInstance = nil
    defeat.confirmed = nil
    if wasArmed and player and player.soul then
        pcall(removeProtection)
        pcall(function() player.soul:RemoveAllBuffsByGuid(kcrRecoveryProtection) end)
    end
end

local function refreshProtection()
    local instance = player.soul:AddBuff(kcrProtection)
    if not instance or instance == 0 then
        error("Could not apply the protection buff")
    end
end

local function scanOpponents()
    local attackers, region = {}, nil
    for _, entity in pairs(System.GetEntitiesInSphere(player:GetWorldPos(), 35) or {}) do
        if entity.id ~= player.id and entity.actor and entity.actor:GetHealth() > 0
            and (isTrue(AI.Hostile(entity.id, player.id))
                or isTrue(AI.IsPersonallyHostile(entity.id, player.id))) then
            local name = entity:GetName():lower()
            local banditRegion = kcrBandits[name]
            if not banditRegion or not entity.soul or not entity.human
                or hasExcludedContext(entity) or (region and region ~= banditRegion) then
                return nil, nil
            end
            region = banditRegion
            attackers[name] = true
        end
    end
    return attackers, region
end

local function hitIsRecent()
    return defeat.lastHit and System.GetCurrTime() - defeat.lastHit.time <= 0.5
end

local function lethalHit()
    return defeat.armed and validHenry()
        and (defeat.confirmed ~= nil or (hitIsRecent() and health() <= 1))
end

local function confirmDefeat()
    if defeat.confirmed then return end
    player.soul:AddBuff(kcrRecoveryProtection)
    defeat.confirmed = System.GetCurrTime()
end

-- Called from the native hitReaction message. Keep the actual attacker WUID;
-- never infer the winner by selecting the closest NPC.
function defeat.hit(wuid, melee)
    if not defeat.armed or defeat.recovering then return end
    if defeat.confirmed then return end
    defeat.lastHit = nil
    if not melee then return end
    local ok, eligible = pcall(function()
        local enemy = XGenAIModule.GetEntityByWUID(wuid)
        return enemy and defeat.attackers[enemy:GetName():lower()]
    end)
    if ok and eligible then
        defeat.lastHit = { wuid = wuid, time = System.GetCurrTime() }
        pcall(function()
            if health() <= 1 then confirmDefeat() end
        end)
    end
end

local function update(blocked)
    if defeat.recovering then return true end
    if not defeat.ready or not validHenry() then
        disarm()
        return false
    end

    if (not blocked or defeat.confirmed) and lethalHit() then
        confirmDefeat()
        -- A failed knockout must not leave Henry protected indefinitely.
        if System.GetCurrTime() - defeat.confirmed > 3 then
            log("No native knockout transition; releasing protection")
            disarm()
            return false
        end
        return true
    end

    if not isTrue(player.soul:IsInCombatDanger()) then
        disarm()
        return false
    end
    if blocked or isTrue(player.actor:IsUnconscious())
        or isTrue(player.human:IsMounted()) or isTrue(player.human:IsInDialog())
        or hasExcludedContext(player) or isTrue(Calendar.IsWorldTimePaused()) then
        disarm()
        return false
    end

    -- Do not interfere with native quest immortality or knockout protection.
    -- When already armed, check again after removing our own lease.
    if defeat.armed then removeProtection() end
    if player.soul:GetDerivedStat("imm") ~= 0 or player.soul:GetDerivedStat("upr") ~= 0 then
        disarm()
        return false
    end

    local attackers, region = scanOpponents()
    local destination = region and nearestSettlement(region, player:GetWorldPos())
    if not destination then
        disarm()
        return false
    end
    defeat.armed = true
    defeat.attackers = attackers
    defeat.destination = destination
    refreshProtection()
    return true
end

function defeat.update(blocked)
    local ok, armed = pcall(update, isTrue(blocked))
    if ok then return armed end
    log("Update failed: " .. tostring(armed))
    pcall(disarm)
    defeat.ready = false
    return false
end

-- The vanilla AI has independent GameOver paths for unconscious enemies.
-- Their guards call this before invoking GameOver.
function defeat.suppressGameOver()
    local ok, result = pcall(function()
        return validHenry() and (defeat.recovering or lethalHit())
    end)
    return ok and result == true
end

local function chooseItems(inventory)
    local available = {}
    for _, category in ipairs(kcrLootCategories) do
        local selected, count = nil, 0
        for _, guid in ipairs(category) do
            if inventory:GetCountOfClass(guid) > 0 then
                count = count + 1
                if math.random(count) == 1 then selected = guid end
            end
        end
        if selected then available[#available + 1] = selected end
    end
    local items = {}
    local count = math.min(math.random(1, 3), #available)
    for i = 1, count do
        items[i] = table.remove(available, math.random(#available))
    end
    return items
end

-- Transfer actual items through the same inventory method used by the game's
-- ItemUtils.GiveItem. Notifications are deferred until Henry wakes up.
local function prepare(data)
    if defeat.recovering or not lethalHit() then return false end
    confirmDefeat()
    if not isTrue(player.actor:IsUnconscious()) then
        if not defeat.knockoutRequested then
            defeat.knockoutRequested = true
            defeat.knockoutInstance = player.soul:AddBuff(knockoutBuff)
        end
        return false
    end

    local enemy = XGenAIModule.GetEntityByWUID(defeat.lastHit.wuid)
    if not enemy or not enemy.inventory or not enemy.actor or isTrue(enemy.actor:IsDead())
        or not defeat.attackers[enemy:GetName():lower()] then
        return false
    end
    if not defeat.destination then return false end

    local items = chooseItems(player.inventory)
    data.kcrX, data.kcrY, data.kcrZ = defeat.destination.x, defeat.destination.y, defeat.destination.z
    defeat.winner = defeat.lastHit.wuid
    defeat.selected = items
    defeat.money = math.floor(player.inventory:GetMoney() * 10 * (3 + 2 * math.random()) / 100)
    defeat.losses = {}
    defeat.transferred = false
    defeat.hours = math.random(2, 4)
    defeat.recovering = true
    return true
end

local function transfer()
    if not defeat.recovering or defeat.transferred then return end
    defeat.transferred = true
    local enemy = XGenAIModule.GetEntityByWUID(defeat.winner)
    if not enemy or not enemy.inventory or not enemy.actor or isTrue(enemy.actor:IsDead()) then return end
    local target = enemy.inventory:GetId()
    local function move(guid, amount)
        if amount <= 0 then return end
        local ok, moved = pcall(function()
            return player.inventory:MoveItemOfClass(target, guid, amount, true)
        end)
        if ok and type(moved) == "number" and moved > 0 then
            defeat.losses[#defeat.losses + 1] = { guid = guid, amount = moved }
        elseif not ok then
            log("Transfer failed: " .. tostring(moved))
        end
    end
    move("5ef63059-322e-4e1b-abe8-926e100c770e", defeat.money)
    for _, guid in ipairs(defeat.selected) do move(guid, 1) end
end

function defeat.transfer()
    local ok, reason = pcall(transfer)
    if not ok then log("Transfer failed: " .. tostring(reason)) end
end

function defeat.prepare(data)
    local ok, result = pcall(prepare, data)
    if ok then return result end
    log("Preparation failed: " .. tostring(result))
    pcall(disarm)
    defeat.ready = false
    return false
end

local function finish()
    local destination = defeat.destination
    if distanceSquared(player:GetWorldPos(), destination) > 100 then
        -- Native teleport interrupts can be interrupted by the downed animation.
        -- Fall back to the same position API used by the game's EntityUtils.
        player:SetWorldPos({ x = destination.x, y = destination.y, z = destination.z })
    end
    if distanceSquared(player:GetWorldPos(), destination) > 100 then
        log("Teleport did not reach " .. destination.name)
    end

    -- Treat the bleeding so the player can survive waking at ten Health.
    local treated, reason = pcall(function()
        for part = 1, 6 do player.soul:HealBleeding(1, part) end
    end)
    if not treated then log("Bleeding treatment failed: " .. tostring(reason)) end
    player.soul:SetState("health", 10)
    Calendar.SetWorldTime(Calendar.GetWorldTime() + defeat.hours * 3600)
    player.soul:SetState("health", 10)
end

function defeat.finish()
    if not defeat.recovering then return end
    local ok, reason = pcall(finish)
    if not ok then log("Recovery failed: " .. tostring(reason)) end

    -- Always release the temporary state even when a recovery step fails.
    local woke, wakeError = pcall(function()
        if defeat.knockoutInstance then player.soul:RemoveBuff(defeat.knockoutInstance) end
        player.soul:SetState("health", 10)
        player.soul:RemoveAllBuffsByGuid(kcrRecoveryProtection)
        player.soul:AddBuff(wakeBuff)
        player.soul:SetState("health", 10)
    end)
    if not woke then log("Wake-up failed: " .. tostring(wakeError)) end
    local losses = defeat.losses
    pcall(disarm)
    defeat.recovering = false
    defeat.selected, defeat.money, defeat.losses, defeat.winner = nil, nil, nil, nil
    defeat.ready = ok and woke
    if woke then
        local generation = defeat.generation
        local attempts = 0
        local function notifyWake()
            if generation ~= defeat.generation or not validHenry() then return end
            if isTrue(player.actor:IsUnconscious()) then
                attempts = attempts + 1
                if attempts < 10 then Script.SetTimer(500, notifyWake)
                else log("Henry is still unconscious after attempted recovery") end
                return
            end
            if ok then Game.SendInfoText("@kcr_defeat_wakeup") end
            for _, loss in ipairs(losses or {}) do
                Game.ShowItemsTransfer(loss.guid, -loss.amount)
            end
        end
        Script.SetTimer(500, notifyWake)
    end
end

-- A native interrupt or graph shutdown can cancel the recovery sequence.
-- Release protections even if the sequence has not reached its last node.
function defeat.abortIfPending()
    if not defeat.recovering then return end
    log("Native recovery sequence interrupted")
    if validHenry() and not isTrue(Game.IsLoadingEngineSaveGame()) then
        defeat.finish()
        return
    end
    pcall(disarm)
    defeat.recovering = false
    defeat.ready = false
end

function defeat:OnGameplayStarted()
    self.generation = self.generation + 1
    self.armed = false
    self.recovering = false
    self.ready = true
    self.attackers = nil
    self.lastHit = nil
    self.destination = nil
    self.knockoutRequested = nil
    self.knockoutInstance = nil
    self.confirmed = nil
    self.selected, self.money, self.losses, self.winner = nil, nil, nil, nil
    self.transferred = false
    pcall(function()
        removeProtection()
        player.soul:RemoveAllBuffsByGuid(kcrRecoveryProtection)
    end)
end

UIAction.RegisterEventSystemListener(defeat, "", "OnGameplayStarted", "OnGameplayStarted")
