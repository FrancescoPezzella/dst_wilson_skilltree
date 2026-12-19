local STRINGS    = GLOBAL.STRINGS

-- Tuning van Scientist/Survivalist
GLOBAL.TUNING.SKILLS.WILSON = GLOBAL.TUNING.SKILLS.WILSON or {}
GLOBAL.TUNING.SKILLS.WILSON.INCLINATION_THRESHOLD    = 3
GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_CRAFT_CHANCE   = 0.10
GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_SANITY_PENALTY = -10
GLOBAL.TUNING.SKILLS.WILSON.SURVIVALIST_STAT_BONUS   = 25

-- Teksten van de balansmeter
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
-- Scientist / Survivalist
----------------------------------------------------------------------------------
local function WilsonGetScientistScore(inst)
    return inst.components.skilltreeupdater:CountSkillTag("scientist") * 1.5
end

local function WilsonGetSurvivalistScore(inst)
    return inst.components.skilltreeupdater:CountSkillTag("survivalist")
end

local function WilsonGetInclination(inst)
    local sci  = WilsonGetScientistScore(inst)
    local sur  = WilsonGetSurvivalistScore(inst)
    local diff = sci - sur
    local stu  = inst.components.skilltreeupdater
    local affinitytype = stu and (
        stu:IsActivated("wilson_allegiance_shadow") and "shadow" or
        stu:IsActivated("wilson_allegiance_lunar")  and "lunar"  or nil
    )
    if affinitytype then
        if diff < 0 then diff = diff - 1
        elseif diff > 0 then diff = diff + 1 end
    end
    if math.abs(diff) >= GLOBAL.TUNING.SKILLS.WILSON.INCLINATION_THRESHOLD then
        return diff > 0 and "scientist" or "survivalist"
    end
    return nil
end

local function WilsonApplySurvivalistBonus(inst, on)
    if on == (inst._wilson_survivalist_applied == true) then return end
    inst._wilson_survivalist_applied = on
    local bonus = GLOBAL.TUNING.SKILLS.WILSON.SURVIVALIST_STAT_BONUS
    local sign  = on and 1 or -1
    if inst.components.health then
        inst.components.health:SetMaxHealth(inst.components.health.maxhealth + sign * bonus)
    end
    if inst.components.hunger then
        inst.components.hunger.max = inst.components.hunger.max + sign * bonus
    end
    if inst.components.sanity then
        inst.components.sanity.max = inst.components.sanity.max + sign * bonus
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
    if not inst.components.skilltreeupdater then return end
    local new = WilsonGetInclination(inst)
    if new == inst._wilson_alignment then return end
    inst._wilson_alignment = new
    WilsonApplyScientistBonus(inst,   new == "scientist")
    WilsonApplySurvivalistBonus(inst, new == "survivalist")
end

AddPrefabPostInit("wilson", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    -- Huidige toestand
    inst._wilson_alignment           = nil
    inst._wilson_scientist_applied   = false
    inst._wilson_survivalist_applied = false
    inst._wilson_builditem_fn = function(inst, data)
        if not data or not data.recipe or not data.item then return end
        -- Transmutaties uitsluiten (al hun receptnamen beginnen met "transmute_")
        if type(data.recipe.name) == "string" and data.recipe.name:find("^transmute_") then return end
        if math.random() < GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_CRAFT_CHANCE then
            local copy = GLOBAL.SpawnPrefab(data.item.prefab, data.item.skinname, data.item.skin_id)
            if copy then inst.components.inventory:GiveItem(copy) end
            inst.components.sanity:DoDelta(GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_SANITY_PENALTY)
        end
    end

    inst:ListenForEvent("onactivateskill_server",   function() WilsonRecalculateAlignment(inst) end)
    inst:ListenForEvent("ondeactivateskill_server", function() WilsonRecalculateAlignment(inst) end)
    inst:ListenForEvent("ms_skilltreeinitialized",  function() WilsonRecalculateAlignment(inst) end)
end)
