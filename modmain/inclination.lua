local STRINGS     = GLOBAL.STRINGS
local Inclination = require("wilson_rework/inclination")

-- Alignment tuning
GLOBAL.TUNING.SKILLS.WILSON = GLOBAL.TUNING.SKILLS.WILSON or {}
GLOBAL.TUNING.SKILLS.WILSON.INCLINATION_THRESHOLD    = 3
GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_CRAFT_CHANCE   = 0.10
GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_SANITY_PENALTY = -10
GLOBAL.TUNING.SKILLS.WILSON.SURVIVALIST_STAT_BONUS   = 25

-- Inclination meter strings
STRINGS.SKILLTREE.PANELS.INCLINATION                          = ""
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_METER_TITLE       = "Research Balance"
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_METER_DESC        =
    "Skills in the Alchemy tree lean Wilson toward Scientific mastery. " ..
    "Skills in the Light, Beard, and Survival trees lean him toward Survival expertise."
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SCIENTIST_TITLE   = "Scientist"
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SCIENTIST_DESC    =
    "Wilson's scientific rigor pays off! When crafting inventory items, " ..
    "there is a 10% chance to produce a free duplicate. " ..
    "This costs 10 Sanity and does not apply to Transmutations."
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SURVIVALIST_TITLE = "Survivalist"
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SURVIVALIST_DESC  =
    "Wilson's survival expertise grows! " ..
    "Maximum Health, Hunger, and Sanity are each increased by 25."

----------------------------------------------------------------------------------
-- Alignment: Scientist / Survivalist
----------------------------------------------------------------------------------
local function WilsonGetInclination(inst)
    local stu      = inst.components.skilltreeupdater
    local affinity = Inclination.GetAffinity(function(id) return stu:IsActivated(id) end)
    return Inclination.GetResult(Inclination.GetDiff(
        stu:CountSkillTag("scientist"), stu:CountSkillTag("survivalist"), affinity))
end

local function GetStats(inst)
    local c = inst.components
    return {
        health = c.health and c.health.currenthealth or 0,
        hunger = c.hunger and c.hunger.current or 0,
        sanity = c.sanity and c.sanity.current or 0,
    }
end

local function WilsonApplySurvivalistBonus(inst, on)
    if on == (inst._wilson_survivalist_applied == true) then return end
    inst._wilson_survivalist_applied = on
    local bonus = GLOBAL.TUNING.SKILLS.WILSON.SURVIVALIST_STAT_BONUS * (on and 1 or -1)
    local lost  = on and inst._wilson_lost_stats or { health = 0, hunger = 0, sanity = 0 }
    local health, hunger, sanity = inst.components.health, inst.components.hunger, inst.components.sanity
    if health then
        -- Not SetMaxHealth: that also heals completely.
        health.maxhealth = health.maxhealth + bonus
        health.currenthealth = math.min(health.currenthealth + lost.health, health:GetMaxWithPenalty())
        health:ForceUpdateHUD(true)
    end
    if hunger then
        hunger.max = hunger.max + bonus
        hunger:SetCurrent(hunger.current + lost.hunger)
    end
    if sanity then
        sanity.max = sanity.max + bonus
        sanity:DoDelta(lost.sanity)
    end
end

local function WilsonApplyScientistBonus(inst, on)
    if on == (inst._wilson_scientist_applied == true) then return end
    inst._wilson_scientist_applied = on
    if on then
        inst:ListenForEvent("builditem", inst._wilson_builditem_fn)
    else
        inst:RemoveEventCallback("builditem", inst._wilson_builditem_fn)
    end
end

local function WilsonRecalculateAlignment(inst)
    -- While loading, skills activate one by one: wait until all of them are there.
    if not inst._wilson_skills_loaded or not inst.components.skilltreeupdater then return end
    local new = WilsonGetInclination(inst)
    if new == inst._wilson_alignment then return end
    inst._wilson_alignment = new
    WilsonApplyScientistBonus(inst,   new == "scientist")
    WilsonApplySurvivalistBonus(inst, new == "survivalist")
end

AddPrefabPostInit("wilson", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    -- Alignment state
    inst._wilson_alignment           = nil
    inst._wilson_scientist_applied   = false
    inst._wilson_survivalist_applied = false
    inst._wilson_builditem_fn = function(inst, data)
        if not data or not data.recipe or not data.item then return end
        -- Exclude transmutations (all transmute recipe names start with "transmute_")
        if type(data.recipe.name) == "string" and data.recipe.name:find("^transmute_") then return end
        if math.random() < GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_CRAFT_CHANCE then
            local copy = GLOBAL.SpawnPrefab(data.item.prefab, data.item.skinname, data.item.skin_id)
            if copy then inst.components.inventory:GiveItem(copy) end
            inst.components.sanity:DoDelta(GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_SANITY_PENALTY)
        end
    end

    inst:ListenForEvent("onactivateskill_server",   function() WilsonRecalculateAlignment(inst) end)
    inst:ListenForEvent("ondeactivateskill_server", function() WilsonRecalculateAlignment(inst) end)
    inst:ListenForEvent("ms_skilltreeinitialized",  function()
        inst._wilson_skills_loaded = true
        WilsonRecalculateAlignment(inst)
        inst._wilson_lost_stats = nil
    end)

    -- Stats load before the skills do, so vanilla caps them at the maximum without the Survivalist bonus.
    -- Remember how much that costs, and give it back together with the bonus.
    local orig_OnSave = inst.OnSave
    inst.OnSave = function(inst, data, ...)
        local lost = inst._wilson_lost_stats
        if inst._wilson_survivalist_applied or lost then
            data.wilson_survivalist_stats = GetStats(inst)
            for k, v in pairs(lost or {}) do
                data.wilson_survivalist_stats[k] = data.wilson_survivalist_stats[k] + v
            end
        end
        if orig_OnSave then return orig_OnSave(inst, data, ...) end
    end

    local orig_OnLoad = inst.OnLoad
    inst.OnLoad = function(inst, data, ...)
        if data and data.wilson_survivalist_stats then
            local lost = GetStats(inst)
            for k, v in pairs(lost) do
                lost[k] = math.max(0, (data.wilson_survivalist_stats[k] or 0) - v)
            end
            inst._wilson_lost_stats = lost
        end
        if orig_OnLoad then return orig_OnLoad(inst, data, ...) end
    end
end)
