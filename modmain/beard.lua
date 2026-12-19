local STRINGS    = GLOBAL.STRINGS

-- Beard
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_3_TITLE      = "Beard Insulation"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_3_DESC       = "Wilson's beard provides 70% more insulation against cold."
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_6_TITLE      = "Beard Growth"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_6_DESC       = "Wilson's beard grows significantly faster."
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_SHAVED_TITLE = "Clean Shaven"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_SHAVED_DESC  =
"Shaving grants an additional 40 sanity (50 total) and 50% more Beard Hair."

STRINGS.SKILLTREE.WILSON.WILSON_BEARD_BEAST_TITLE  = "Beast of a Man"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_BEAST_DESC   =
"Gain 2.5%, 5%, or 7.5% protection against physical damage based on your beard's length (stage 1/2/3)."
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_GOOP_TITLE   = "Five o' Clock Shadow"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_GOOP_DESC    =
"Consume Glommer's Goop, Milky Whites, or Phlegm to instantly grow your beard to the next level."

STRINGS.SKILLTREE.WILSON.WILSON_BEARD_1_LOCK_DESC  = "Unlock at least 3 Beard skills to access these."
-- Beard storage skill unchanged
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_CHILLY_TITLE = "Chilly Beard"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_CHILLY_DESC  =
"Wilson's beard chills food in the beard inventory, slowing spoilage."

----------------------------------------------------------------------------------
-- Beard helpers
----------------------------------------------------------------------------------
-- Intended: Wilson also gets this bonus when another player shaves him.
-- (The 10 sanity from vanilla is only given when he shaves himself.)
local function ApplyShavedSanityBonus(inst)
    local stu = inst.components.skilltreeupdater
    if stu and inst.components.sanity then
        local bonus = 0
        if stu:IsActivated("wilson_beard_shaved") then
            bonus = 40
        end
        if bonus > 0 then
            inst.components.sanity:DoDelta(bonus)
        end
    end
end

local function SpawnBonusBeardHair(beard, bits_before, mult)
    local extra = math.ceil((bits_before - beard.bits) * mult)
    if extra > 0 and beard.prize ~= nil then
        for k = 1, extra do
            local bit = GLOBAL.SpawnPrefab(beard.prize)
            local x, y, z = beard.inst.Transform:GetWorldPosition()
            bit.Transform:SetPosition(x, y + 2, z)
            local speed = 1 + math.random()
            local angle = math.random() * GLOBAL.TWOPI
            bit.Physics:SetVel(speed * math.cos(angle), 2 + math.random() * 3, speed * math.sin(angle))
        end
    end
end

local function RefreshBeastProtection(inst)
    local stu = inst.components.skilltreeupdater
    local combat = inst.components.combat
    if not combat then return end

    if not (stu and stu:IsActivated("wilson_beard_beast")) then
        combat.externaldamagetakenmultipliers:RemoveModifier(inst, "wilson_beard_beast")
        return
    end

    local bits = inst.components.beard and inst.components.beard.bits or 0
    local BITS = GLOBAL.TUNING.WILSON_BEARD_BITS
    if bits >= BITS.LEVEL3 then
        combat.externaldamagetakenmultipliers:SetModifier(inst, 0.925, "wilson_beard_beast")
    elseif bits >= BITS.LEVEL2 then
        combat.externaldamagetakenmultipliers:SetModifier(inst, 0.95, "wilson_beard_beast")
    elseif bits >= BITS.LEVEL1 then
        combat.externaldamagetakenmultipliers:SetModifier(inst, 0.975, "wilson_beard_beast")
    else
        combat.externaldamagetakenmultipliers:RemoveModifier(inst, "wilson_beard_beast")
    end
end

AddComponentPostInit("beard", function(self)
    local orig_Shave = self.Shave
    self.Shave = function(self_beard, who, withwhat)
        local bits_before = self_beard.bits
        local result, reason = orig_Shave(self_beard, who, withwhat)
        if result then
            local stu = self_beard.inst.components.skilltreeupdater
            if stu and stu:IsActivated("wilson_beard_shaved") then
                SpawnBonusBeardHair(self_beard, bits_before, 0.5)
            end
        end
        return result, reason
    end

    local orig_UpdateBeardInventory = self.UpdateBeardInventory
    self.UpdateBeardInventory = function(self_beard)
        orig_UpdateBeardInventory(self_beard)
        self_beard.inst:PushEvent("wilson_beard_bits_changed")
    end
end)

-- Five o' Clock Shadow: eating Glommer's Goop advances beard to next level
local function AdvanceBeardLevel(beard)
    local next_day = nil
    for k in pairs(beard.callbacks) do
        if k > beard.daysgrowth then
            if next_day == nil or k < next_day then
                next_day = k
            end
        end
    end
    if next_day ~= nil then
        beard.daysgrowth = next_day
        local cb = beard.callbacks[next_day]
        if cb then cb(beard.inst, beard.skinname) end
        beard:UpdateBeardInventory()
    end
end

local function GoopEaten(food, eater)
    if eater and eater.prefab == "wilson" then
        local stu = eater.components.skilltreeupdater
        if stu and stu:IsActivated("wilson_beard_goop") then
            local beard = eater.components.beard
            if beard then AdvanceBeardLevel(beard) end
        end
    end
end

local function AddGoopHook(prefab_name)
    AddPrefabPostInit(prefab_name, function(inst)
        if not GLOBAL.TheWorld.ismastersim then return end
        if inst.components.edible then
            local orig_oneaten = inst.components.edible.oneaten
            inst.components.edible.oneaten = function(food, eater)
                if orig_oneaten then orig_oneaten(food, eater) end
                GoopEaten(food, eater)
            end
        end
    end)
end

AddGoopHook("glommerfuel")
AddGoopHook("milkywhites")
AddGoopHook("phlegm")

-- Chilly Beard: tag the beard_sack with "fridge" + "nocool"
local function RefreshChillyTags(beardsack)
    local owner = beardsack.components.inventoryitem and beardsack.components.inventoryitem.owner
    local has_chilly = owner
        and owner.components.skilltreeupdater
        and owner.components.skilltreeupdater:IsActivated("wilson_beard_chilly")

    if has_chilly and not beardsack:HasTag("fridge") then
        beardsack:AddTag("fridge")
        beardsack:AddTag("nocool")
    elseif not has_chilly and beardsack:HasTag("fridge") then
        beardsack:RemoveTag("fridge")
        beardsack:RemoveTag("nocool")
    end
end

-- On rejoin the sack is equipped during inventory load, before skills are activated,
-- and skills then activate with fromload=true. These vanilla events fire on that path too.
local CHILLY_REFRESH_EVENTS = { "ms_skilltreeinitialized", "onactivateskill_server", "ondeactivateskill_server" }

local function BeardSackPostInit(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    inst:ListenForEvent("equipped", function(inst, data)
        RefreshChillyTags(inst)
        if data and data.owner then
            inst._chilly_owner   = data.owner
            inst._chilly_watcher = function() RefreshChillyTags(inst) end
            for _, ev in ipairs(CHILLY_REFRESH_EVENTS) do
                inst:ListenForEvent(ev, inst._chilly_watcher, data.owner)
            end
        end
    end)

    inst:ListenForEvent("unequipped", function(inst, data)
        if inst._chilly_owner and inst._chilly_watcher then
            for _, ev in ipairs(CHILLY_REFRESH_EVENTS) do
                inst:RemoveEventCallback(ev, inst._chilly_watcher, inst._chilly_owner)
            end
            inst._chilly_owner   = nil
            inst._chilly_watcher = nil
        end
        RefreshChillyTags(inst)
    end)
end

AddPrefabPostInit("beard_sack_1", BeardSackPostInit)
AddPrefabPostInit("beard_sack_2", BeardSackPostInit)
AddPrefabPostInit("beard_sack_3", BeardSackPostInit)

AddPrefabPostInit("wilson", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    -- Shaved sanity bonus + protection refresh
    inst:ListenForEvent("shaved", function(inst)
        ApplyShavedSanityBonus(inst)
        RefreshBeastProtection(inst)
    end)

    -- Beast of a Man protection refresh on beard growth
    inst:ListenForEvent("wilson_beard_bits_changed", function(inst)
        RefreshBeastProtection(inst)
    end)
end)
