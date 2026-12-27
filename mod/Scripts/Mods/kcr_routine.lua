-- Recipe data, product IDs, and localized ingredient labels are supplied by the build.
local routine = {}
KcrRoutine = routine

local normalPerk = "3dd7d032-c671-4c06-8b4a-c7512df59569"
local matterI = "f9de0477-2f59-4eec-b522-fa943f542277"
local matterII = "5488b9c9-f2dc-4475-81d9-6d7ef3c81773"
local recipeByIngredients = {}
local productRecipes = {}
local ingredientClasses = {}
for _, recipe in ipairs(recipes) do
    recipeByIngredients[recipe.signature] = recipe
    for quality, product in ipairs(recipe.products) do
        -- Some recipes (e.g. Lethean Water) use the same item at every quality.
        -- Their item ID alone proves only the lowest quality.
        if not productRecipes[product.guid] then
            productRecipes[product.guid] = {recipe = recipe, quality = math.min(quality, 3)}
        end
    end
    for _, ingredient in ipairs(recipe.ingredients) do
        ingredientClasses[ingredient.guid] = true
        if ingredient.dried ~= "" then ingredientClasses[ingredient.dried] = true end
    end
end

local function isTrue(value)
    return value == true or value == 1
end

local function hasPerk(soul, id)
    return isTrue(soul:HasPerk(id, false))
end

local function isHenry(user)
    if not user or not player or user.id ~= player.id or not user.soul or not user.inventory
        or not hasPerk(user.soul, normalPerk) then return false end
    local name = tostring(user.soul:GetNameStringId()):gsub("^@", ""):lower()
    return name == "26" or name == "char_26" or name == "char_26_uiname"
        or user:GetName():lower() == "player_henry"
        or isTrue(user.soul:HasScriptContext("kcr_normal_henry"))
end

local function knownRecipe(soul, recipe)
    for _, perk in ipairs(recipe.known) do
        if hasPerk(soul, perk) then return true end
    end
    return false
end

local function mastery(soul, recipe)
    for quality = 3, 1, -1 do
        if hasPerk(soul, recipe.mastery[quality]) then return quality end
    end
end

local function logError(reason)
    if not routine.reportedError then
        routine.reportedError = true
        System.LogAlways("[KingdomComeRefined] Routine: " .. tostring(reason))
    end
end

local function resolveIngredient(label)
    if type(label) ~= "string" then return nil end
    label = label:match("^%s*(.-)%s*$"):gsub("^@", "")
    -- Native flags may include the number of prepared portions.
    local name = label:gsub("^%d+%s*[xX]%s*", ""):gsub("%s*[xX]%s*%d+$", "")
        :gsub("^%d+%s*×%s*", ""):gsub("%s*×%s*%d+$", "")
        :gsub("%s*%(%d+%)$", "")
    return ingredientLabels[label] or ingredientLabels[name] or ingredientLabels[name:lower()]
end

local function preparedRecipe(actor)
    -- The native ingredient pouches occupy alchemy types 7 through 12 and 20.
    local ingredients, count = {}, 0
    for _, slot in ipairs({7, 8, 9, 10, 11, 12, 20}) do
        if isTrue(Alchemy.IsUsableVisibleFor(actor.id, slot)) then
            local label = Alchemy.GetFlagTextFor(actor.id, slot)
            if type(label) == "string" and label ~= "" then
                local guid = resolveIngredient(label)
                if not guid then return nil end
                if not ingredients[guid] then
                    ingredients[guid] = true
                    count = count + 1
                end
            end
        end
    end
    if count == 0 then return nil end
    local ids = {}
    for guid in pairs(ingredients) do ids[#ids + 1] = guid end
    table.sort(ids)
    local recipe = recipeByIngredients[table.concat(ids, "|")]
    if recipe and knownRecipe(actor.soul, recipe) then return recipe end
end

local function ingredientSnapshot(inventory)
    local counts = {}
    for guid in pairs(ingredientClasses) do counts[guid] = inventory:GetCountOfClass(guid) end
    return counts
end

local function selectionAfterExit(session)
    -- A cancelled manual attempt is not a new prepared batch. Also refuse
    -- a prepared recipe if the minigame has already removed its ingredients.
    local recipe = session.selected
    if not recipe or session.manual then return session.completed end
    for _, ingredient in ipairs(recipe.ingredients) do
        for _, guid in ipairs({ingredient.guid, ingredient.dried}) do
            if guid ~= "" and session.actor.inventory:GetCountOfClass(guid) < session.inputs[guid] then
                return session.completed
            end
        end
    end
    return recipe
end

local function sampleManualResult(session)
    local result
    local ambiguous = false
    for guid, product in pairs(productRecipes) do
        local count = session.actor.inventory:GetCountOfClass(guid)
        if session.manual and count > session.products[guid] then
            if result and result.recipe ~= product.recipe then
                ambiguous = true
            elseif not result or product.quality > result.quality then
                result = product
            end
        end
        session.products[guid] = count
    end
    if not result or ambiguous then return end
    local actor, recipe = session.actor, result.recipe
    local previous = mastery(actor.soul, recipe)
    if not previous or result.quality > previous then
        actor.soul:AddPerk(recipe.mastery[result.quality])
    end
    session.selected = recipe
    session.completed = recipe
    session.manual = false
    session.inputs = ingredientSnapshot(actor.inventory)
end

local function pollSession(session)
    if routine.session ~= session then return end
    if not isHenry(session.actor) or not System.GetEntity(session.bench.id) then
        routine.session = nil
        return
    end
    if session.bench.nUserId ~= 0 then
        session.started = true
        local recognized, candidate = pcall(preparedRecipe, session.actor)
        if not recognized then candidate = nil end
        if candidate and candidate == session.previousCandidate and candidate ~= session.prepared then
            session.prepared = candidate
            session.selected = candidate
        end
        session.previousCandidate = candidate
        sampleManualResult(session)
    elseif session.started then
        -- The result can arrive together with the minigame's normal exit.
        sampleManualResult(session)
        routine.selected = selectionAfterExit(session)
        routine.session = nil
        return
    elseif System.GetCurrTime() - session.requestTime > 5 then
        routine.session = nil
        return
    end
    Script.SetTimer(500, function()
        local ok, reason = pcall(pollSession, session)
        if not ok then
            routine.session = nil
            logError(reason)
        end
    end)
end

-- Track every genuine manual session, even before Routine is unlocked.
function routine.begin(bench, actor)
    if not isHenry(actor) then return end
    local ok, reason = pcall(function()
        local session = {bench = bench, actor = actor, requestTime = System.GetCurrTime(), products = {}}
        session.inputs = ingredientSnapshot(actor.inventory)
        for guid in pairs(productRecipes) do
            session.products[guid] = actor.inventory:GetCountOfClass(guid)
        end
        routine.session = session
        routine.selected = nil
        pollSession(session)
    end)
    if not ok then
        routine.session = nil
        logError(reason)
    end
end

function routine.manualAction(item)
    local session = routine.session
    if session and item.nUserId ~= 0 then session.manual = true end
end

local function ingredientsFor(inventory, recipe)
    local entries = {}
    for _, ingredient in ipairs(recipe.ingredients) do
        local remaining = ingredient.count
        for _, guid in ipairs({ingredient.guid, ingredient.dried}) do
            if guid ~= "" and remaining > 0 then
                local before = inventory:GetCountOfClass(guid)
                local amount = math.min(before, remaining)
                if amount > 0 then
                    entries[#entries + 1] = {guid = guid, before = before, amount = amount}
                    remaining = remaining - amount
                end
            end
        end
        if remaining > 0 then return nil end
    end
    return entries
end

local function available(bench, actor)
    return isHenry(actor) and not routine.session and not routine.busy
        and hasPerk(actor.soul, routinePerk) and bench.nUserId == 0
        and isTrue(bench:IsUsable(actor)) and isTrue(Minigame.CanUseMinigame(actor.id))
        and not isTrue(actor.soul:HasScriptContext("minigame_disabledAlchemy"))
end

local function addAction(bench, actor, firstFast, actions)
    if not available(bench, actor) then return end
    local native
    for _, action in ipairs(actions) do
        if action.interactionName == inr_alchemy and isTrue(action.enabled) then native = action end
    end
    if not native then return end
    local recipe = routine.selected
    local hint, reason = "kcr_routine_select", "kcr_routine_unmastered"
    local enabled = false
    if recipe then
        hint = recipe.hint
        if knownRecipe(actor.soul, recipe) and mastery(actor.soul, recipe) then
            enabled = ingredientsFor(actor.inventory, recipe) ~= nil
            reason = "kcr_routine_ingredients"
        end
    end
    -- Release opens the native bench, holding repeats the selected recipe.
    native.hintType = AHT_RELEASE
    local action = Action():hint("@" .. hint):action("use"):hintType(AHT_HOLD)
        :interaction(inr_alchemy):enabled(enabled):func(routine.brew)
    if not enabled then action:reason("@" .. reason) end
    AddInteractorAction(actions, firstFast, action)
end

function routine.addAction(bench, actor, firstFast, actions)
    local ok, reason = pcall(addAction, bench, actor, firstFast, actions)
    if not ok then logError(reason) end
end

local function completeBatch(inventory, entries, product, quantity)
    local productBefore = inventory:GetCountOfClass(product.guid)
    local ok, reason = pcall(function()
        for _, ingredient in ipairs(entries) do
            inventory:DeleteItemOfClass(ingredient.guid, ingredient.amount)
            if ingredient.before - inventory:GetCountOfClass(ingredient.guid) ~= ingredient.amount then
                error("Could not consume recipe ingredients")
            end
        end
        inventory:CreateItem(product.guid, 1, quantity)
        if inventory:GetCountOfClass(product.guid) - productBefore ~= quantity then
            error("Could not create the complete potion batch")
        end
    end)
    if ok then return true end
    -- No yield is granted if the ingredient transaction or item creation fails.
    local restored, rollbackError = pcall(function()
        local added = inventory:GetCountOfClass(product.guid) - productBefore
        if added > 0 then inventory:DeleteItemOfClass(product.guid, added) end
        if inventory:GetCountOfClass(product.guid) ~= productBefore then error("Could not roll back the potion batch") end
        for _, ingredient in ipairs(entries) do
            local missing = ingredient.before - inventory:GetCountOfClass(ingredient.guid)
            if missing > 0 then inventory:CreateItem(ingredient.guid, 1, missing) end
            if inventory:GetCountOfClass(ingredient.guid) ~= ingredient.before then
                error("Could not restore recipe ingredients")
            end
        end
    end)
    logError(restored and reason or rollbackError)
    return false
end

local function brew(bench, actor)
    if not available(bench, actor) then return end
    local recipe = routine.selected
    if not recipe or not knownRecipe(actor.soul, recipe) then return end
    local quality = mastery(actor.soul, recipe)
    if not quality then return end
    local entries = ingredientsFor(actor.inventory, recipe)
    if not entries then
        Game.SendInfoText("@kcr_routine_ingredients")
        return
    end
    local product = recipe.products[quality]
    local quantity = math.min(2, product.yield)
    if product.yield > 1 then
        if hasPerk(actor.soul, matterI) then quantity = quantity + 1 end
        if hasPerk(actor.soul, matterII) then quantity = quantity + 2 end
    end
    routine.busy = true
    if completeBatch(actor.inventory, entries, product, quantity) then
        actor.soul:AddSkillXP("alchemy", recipe.xp * xpMultipliers[quality] * 0.1)
        Game.ShowItemsTransfer(product.guid, quantity)
    else
        Game.SendInfoText("@kcr_routine_failure")
    end
end

function routine.brew(bench, actor)
    local ok, reason = pcall(brew, bench, actor)
    routine.busy = false
    if not ok then logError(reason) end
end

function routine:reset()
    self.session = nil
    self.selected = nil
    self.busy = false
    self.reportedError = false
end

UIAction.RegisterEventSystemListener(routine, "", "OnGameplayStarted", "reset")
UIAction.RegisterEventSystemListener(routine, "", "OnLoadingComplete", "reset")
UIAction.RegisterEventSystemListener(routine, "", "OnGameplayEnded", "reset")
