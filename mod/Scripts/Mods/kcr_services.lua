-- The build prepends mentorProfiles and mentorByName from skill_teacher.xml.
local services = { generation = 0 }
KcrServices = services

local normalPerk = "3dd7d032-c671-4c06-8b4a-c7512df59569"
local function buff(number)
    return string.format("b6138ea1-c1d0-45fc-9a20-67a308aa00%02d", number)
end

local flags, mentors = {}, {}
local owner, ownerSoul
local activeMentor, mentorProgress, mentorTime = nil, {}, nil
local skillCosts = {}

local function isTrue(value)
    return value == true or value == 1
end

local function isNormal(actor)
    return actor and actor.soul and (isTrue(actor.soul:HasPerk(normalPerk, false))
        or isTrue(actor.soul:HasScriptContext("kcr_normal_henry")))
end

local function bindOwner(actor)
    if owner ~= actor.id or ownerSoul ~= actor.soul then
        flags, mentors = {}, {}
        owner = actor.id
        ownerSoul = actor.soul
        activeMentor, mentorProgress, mentorTime = nil, {}, nil
    end
end

-- The flags have unique KCR GUIDs. Their lifetime is controlled by this
-- script, so the last requested state is sufficient to avoid repeat writes.
local function setFlag(soul, states, number, enabled)
    enabled = isTrue(enabled)
    if states[number] == enabled then return end
    local id = buff(number)
    if enabled then
        soul:AddBuff(id)
    else
        soul:RemoveAllBuffsByGuid(id)
    end
    states[number] = enabled
end

function services.setBed(wuid)
    local actor = player or g_localActor
    if not isNormal(actor) then return end
    bindOwner(actor)
    local bed = XGenAIModule.GetEntityByWUID(wuid)
    local quality = bed and bed.GetSleepQuality and bed:GetSleepQuality()
    setFlag(actor.soul, flags, 1, quality == 1)
    setFlag(actor.soul, flags, 2, quality == 0)
end

function services.clearBed()
    local actor = player or g_localActor
    if actor and actor.soul then
        setFlag(actor.soul, flags, 1, false)
        setFlag(actor.soul, flags, 2, false)
    end
end

local function updateMentors(actor)
    local nearby = {}
    for _, entity in pairs(System.GetEntitiesInSphere(actor:GetWorldPos(), 15) or {}) do
        if entity.id ~= actor.id and entity.soul and entity.actor then
            local name = entity:GetName():lower()
            local mentor = mentorByName[name]
            if mentor then
                nearby[entity.id] = true
                local entry = mentors[entity.id]
                if not entry then
                    entry = { flags = {} }
                    mentors[entity.id] = entry
                end
                -- Six flags identify a profile to the native purchase graph.
                for bit = 0, 5 do
                    local enabled = math.floor(mentor / (2 ^ bit)) % 2 == 1
                    setFlag(entity.soul, entry.flags, 21 + bit, enabled)
                end
            end
        end
    end
    for id, entry in pairs(mentors) do
        if not nearby[id] then
            local entity = System.GetEntity(id)
            if entity and entity.soul then
                for number in pairs(entry.flags) do
                    setFlag(entity.soul, entry.flags, number, false)
                end
            end
            mentors[id] = nil
        end
    end
end

-- Skill progress is a fraction of the current level's XP requirement.
-- Reconstruct total earned XP, including crossing one or more levels.
local function skillExperience(soul, skill)
    local level = math.floor(soul:GetSkillLevel(skill))
    local cap = RPG and RPG.SkillCap or 30
    if level < 1 or level > cap then return nil end
    local costs = skillCosts[skill]
    if not costs then
        costs = {}
        skillCosts[skill] = costs
    end
    local total = 0
    local last = math.min(level, cap - 1)
    for current = 1, last do
        if costs[current] == nil then
            costs[current] = soul:GetNextLevelSkillXP(skill, current)
        end
        local cost = costs[current]
        if type(cost) ~= "number" or cost <= 0 then return nil end
        if current < level then total = total + cost end
    end
    local progress = 0
    if level < cap then
        progress = soul:GetSkillProgress(skill)
        if type(progress) ~= "number" or progress < 0 or progress > 1 then return nil end
        total = total + progress * costs[level]
    end
    return { xp = total, level = level, progress = progress }
end

local function updateMentorship(actor)
    local soul = actor.soul
    local now = Calendar.GetWorldTime()
    if mentorTime and now < mentorTime then
        activeMentor, mentorProgress = nil, {}
    end
    mentorTime = now
    local number = 0
    if isTrue(soul:HasScriptContext("kcr_mentorship")) then
        for bit = 0, 5 do
            if isTrue(soul:HasScriptContext("kcr_mentor_bit_" .. bit)) then
                number = number + 2 ^ bit
            end
        end
    end
    local profile = mentorProfiles[number]
    if profile ~= activeMentor then
        activeMentor, mentorProgress = profile, {}
    end
    if not activeMentor then return end

    -- The native data exposes individual XP modifiers for six skills.
    -- For the other skills, award 5% of the XP actually earned while the
    -- mentorship buff is active. Only these skills need progress tracking.
    for _, skill in ipairs(activeMentor) do
        local sample = skillExperience(soul, skill)
        local previous = mentorProgress[skill]
        if sample then
            sample.remainder = previous and previous.remainder or 0
            sample.awardScale = previous and previous.awardScale or 1
            if previous then
                local earned = sample.xp - previous.xp
                -- An unchanged fraction with a changed level can be a
                -- temporary skill modifier or a direct level adjustment.
                local sameProgress = math.abs(sample.progress - previous.progress) < 0.00001
                local levelAdjustment = sample.level ~= previous.level and sameProgress
                if earned > 0.00001 and not levelAdjustment then
                    sample.remainder = sample.remainder + earned * 0.05
                    local award = math.floor(sample.remainder / sample.awardScale)
                    if award >= 1 then
                        mentorProgress[skill] = nil
                        soul:AddSkillXP(skill, award)
                        local after = skillExperience(soul, skill)
                        if after then
                            -- Subtract what the engine actually awarded, so
                            -- Numbskull and rounding cannot compound the bonus.
                            local granted = math.max(0, after.xp - sample.xp)
                            after.remainder = sample.remainder - granted
                            after.awardScale = granted > 0
                                and math.max(0.1, math.min(10, granted / award)) or sample.awardScale
                            sample = after
                        else
                            sample = nil
                        end
                    end
                elseif earned < 0 then
                    sample.remainder = 0
                end
            end
        end
        mentorProgress[skill] = sample
    end
end

local function update(actor)
    if not actor or not actor.soul then return end
    bindOwner(actor)
    if not isNormal(actor) then return end
    updateMentors(actor)
    updateMentorship(actor)
end

function services:OnGameplayStarted()
    self.generation = self.generation + 1
    local generation = self.generation
    owner, ownerSoul = nil, nil
    local function tick()
        if KcrServices ~= services or generation ~= services.generation then return end
        local actor = g_localActor and g_localActor.soul and g_localActor or player
        local ok, message = pcall(update, actor)
        if not ok and services.lastError ~= message then
            System.LogAlways("[KCR services] " .. tostring(message))
            services.lastError = message
        end
        Script.SetTimer(500, tick)
    end
    Script.SetTimer(500, tick)
end

function services:OnGameplayEnded()
    self.generation = self.generation + 1
end

UIAction.RegisterEventSystemListener(services, "", "OnGameplayStarted", "OnGameplayStarted")
UIAction.RegisterEventSystemListener(services, "", "OnLoadingComplete", "OnGameplayStarted")
UIAction.RegisterEventSystemListener(services, "", "OnGameplayEnded", "OnGameplayEnded")
