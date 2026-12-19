Assets = {
    Asset("IMAGE", "images/skilltree/wilson_skilltree.tex"),
    Asset("ATLAS", "images/skilltree/wilson_skilltree.xml"),
    Asset("IMAGE", "images/skilltree/icon-lightfooted.tex"),
    Asset("ATLAS", "images/skilltree/icon-lightfooted.xml"),
    Asset("IMAGE", "images/skilltree/icon-efficient-illumination.tex"),
    Asset("ATLAS", "images/skilltree/icon-efficient-illumination.xml"),
    Asset("IMAGE", "images/skilltree/icon-refueling.tex"),
    Asset("ATLAS", "images/skilltree/icon-refueling.xml"),
    Asset("IMAGE", "images/skilltree/icon-boss-deerclops.tex"),
    Asset("ATLAS", "images/skilltree/icon-boss-deerclops.xml"),
    Asset("IMAGE", "images/skilltree/icon-boss-moose.tex"),
    Asset("ATLAS", "images/skilltree/icon-boss-moose.xml"),
    Asset("IMAGE", "images/skilltree/icon-shaven.tex"),
    Asset("ATLAS", "images/skilltree/icon-shaven.xml"),
    Asset("IMAGE", "images/skilltree/icon-beast.tex"),
    Asset("ATLAS", "images/skilltree/icon-beast.xml"),
    Asset("IMAGE", "images/skilltree/icon-goop.tex"),
    Asset("ATLAS", "images/skilltree/icon-goop.xml"),
    Asset("IMAGE", "images/skilltree/icon-chilly.tex"),
    Asset("ATLAS", "images/skilltree/icon-chilly.xml"),
    Asset("IMAGE", "images/skilltree/icon-survival.tex"),
    Asset("ATLAS", "images/skilltree/icon-survival.xml"),
    Asset("IMAGE", "images/skilltree/wilson_scientist.tex"),
    Asset("ATLAS", "images/skilltree/wilson_scientist.xml"),
    Asset("IMAGE", "images/skilltree/wilson_survivalist.tex"),
    Asset("ATLAS", "images/skilltree/wilson_survivalist.xml"),
    Asset("IMAGE", "images/skilltree/shadow_pouch_wilson.tex"),
    Asset("ATLAS", "images/skilltree/shadow_pouch_wilson.xml"),
    Asset("IMAGE", "images/skilltree/lunar_pouch_wilson.tex"),
    Asset("ATLAS", "images/skilltree/lunar_pouch_wilson.xml"),

    Asset("ATLAS", "images/shadow_pouch.xml"),
    Asset("IMAGE", "images/shadow_pouch.tex"),
    Asset("ATLAS", "images/inventoryimages/shadow_pouch_smol.xml"),
    Asset("IMAGE", "images/inventoryimages/shadow_pouch_smol.tex"),
    Asset("ANIM", "anim/shadow_pouch.zip"),
    Asset("ATLAS", "images/lunar_pouch.xml"),
    Asset("IMAGE", "images/lunar_pouch.tex"),
    Asset("ATLAS", "images/inventoryimages/lunar_pouch_smol.xml"),
    Asset("IMAGE", "images/inventoryimages/lunar_pouch_smol.tex"),
    Asset("ANIM", "anim/lunar_pouch.zip"),
}

PrefabFiles = {
    "shadow_pouch",
    "lunar_pouch",
}

RegisterSkilltreeBGForCharacter("images/skilltree/wilson_skilltree.xml", "wilson")
----------------------------------------------------------------------------------

local STRINGS    = GLOBAL.STRINGS
local EQUIPSLOTS = GLOBAL.EQUIPSLOTS
local Ingredient = GLOBAL.Ingredient
local AllRecipes = GLOBAL.AllRecipes

-- The "Backpack slot" mod replaces EQUIPSLOTS entirely, dropping BEARD.
-- Restore it so beard_sack.lua doesn't crash when Wilson's beard grows.
if EQUIPSLOTS.BEARD == nil then
    EQUIPSLOTS.BEARD = "beard"
end
----------------------------------------------------------------------------------
modimport("modmain/inclination")

modimport("modmain/light")
----------------------------------------------------------------------------------
-- Alchemy
----------------------------------------------------------------------------------
modimport("modmain/recipe_helpers")

modimport("modmain/alchemy")


-- Allegiance transmutes (skill-gated by shadow / lunar allegiance)
STRINGS.RECIPE_DESC.TRANSMUTE_HORRORFUEL_FROM_NIGHTMAREFUEL    = "Transmute Nightmare Fuel into Pure Horror."
STRINGS.RECIPE_DESC.TRANSMUTE_MOONGLASS_CHARGED_FROM_MOONGLASS = "Transmute Moon Shards into Infused Moon Shards."
-- Recreated (not SetIngredients) to fix crafting-menu order — see CLAUDE.md.
DisableRecipe("transmute_horrorfuel")
DisableRecipe("transmute_dreadstone")
DisableRecipe("transmute_purebrilliance")
AddRecipe2("transmute_horrorfuel", { Ingredient("dreadstone", 1) }, GLOBAL.TECH.NONE, {
    product       = "horrorfuel",
    numtogive     = 2,
    image         = "horrorfuel.tex",
    builder_skill = "wilson_allegiance_shadow",
    description   = "transmute_horrorfuel",
}, { "CHARACTER" })
AddTransmute("transmute_dreadstone", { Ingredient("horrorfuel", 2) }, "wilson_allegiance_shadow", "dreadstone")
AddTransmute("transmute_purebrilliance", { Ingredient("moonglass_charged", 2) }, "wilson_allegiance_lunar",
    "purebrilliance")
AddTransmute("transmute_horrorfuel_from_nightmarefuel",
    { Ingredient("nightmarefuel", 8) }, "wilson_allegiance_shadow", "horrorfuel")
AddTransmute("transmute_moonglass_charged_from_moonglass",
    { Ingredient("moonglass", 3) }, "wilson_allegiance_lunar", "moonglass_charged")

STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_LOCK_1_DESC = "Learn 10 skills to unlock."
STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_SHADOW_DESC =
    "The Queen will reward your loyalty with the secrets of Shadow Transmutation. " ..
    "Give Pure Horror to the Shadow Queen through a Thulecite Medallion to temporarily satisfy her desire and call of the shadows."
STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_LUNAR_DESC  =
    "The Cryptic Founder will reward your curiosity with the secrets of Lunar Transmutation. " ..
    "Offer Pure Brilliance to the Moon God through his portal (the Moon Dial) to fight against the darkness."

-- Shadow Pouch skill strings
STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_TITLE     = "Shadow Pouch"
STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_DESC      =
"Craft a Shadow Pouch with 12 slots. Food inside spoils faster, but perished items turn into Nightmare Fuel."
-- Lunar Pouch skill strings
STRINGS.SKILLTREE.WILSON.WILSON_LUNAR_POUCH_TITLE      = "Lunar Pouch"
STRINGS.SKILLTREE.WILSON.WILSON_LUNAR_POUCH_DESC       =
"Craft a Lunar Pouch with 10 slots. Food spoils 50% slower and the pouch grants +2 sanity per minute while worn."

-- Register container widget params so the client replica can find them by prefab name
local containers                                       = GLOBAL.require("containers")
containers.params["shadow_pouch"]                      = containers.params["piggyback"]

-- Lunar Pouch: 10 slots. There's no vanilla "2x5" pack background, so reuse
-- Piggyback's taller 2x6 frame and only populate its first 5 rows (10 slots) —
-- the bottom row's background outline stays decorative/unused.
local lunar_pouch_params =
{
    widget =
    {
        slotpos   = {},
        animbank  = containers.params.piggyback.widget.animbank,
        animbuild = containers.params.piggyback.widget.animbuild,
        pos       = containers.params.piggyback.widget.pos,
    },
    issidewidget = containers.params.piggyback.issidewidget,
    type         = containers.params.piggyback.type,
    openlimit    = containers.params.piggyback.openlimit,
}
for y = 0, 4 do
    table.insert(lunar_pouch_params.widget.slotpos, GLOBAL.Vector3(-162, -75 * y + 170, 0))
    table.insert(lunar_pouch_params.widget.slotpos, GLOBAL.Vector3(-162 + 75, -75 * y + 170, 0))
end
containers.params["lunar_pouch"] = lunar_pouch_params

-- Shadow Pouch item
GLOBAL.STRINGS.NAMES.SHADOW_POUCH                      = "Shadow Pouch"
GLOBAL.STRINGS.RECIPE_DESC.SHADOW_POUCH                = "A dark pouch cursed by the shadows."
AddRecipe2("shadow_pouch",
    { Ingredient("horrorfuel", 2), Ingredient("livinglog", 1), Ingredient("nitre", 2) },
    GLOBAL.TECH.NONE,
    {
        builder_tag = "shadow_pouch_crafter",
        atlas = "images/inventoryimages/shadow_pouch_smol.xml",
        image = "shadow_pouch_smol.tex"
    },
    { "CHARACTER" })

-- Lunar Pouch item
GLOBAL.STRINGS.NAMES.LUNAR_POUCH       = "Lunar Pouch"
GLOBAL.STRINGS.RECIPE_DESC.LUNAR_POUCH = "A celestial pouch blessed by the moon."
AddRecipe2("lunar_pouch",
    { Ingredient("purebrilliance", 2), Ingredient("moonrock", 4), Ingredient("nitre", 2) },
    GLOBAL.TECH.NONE,
    {
        builder_tag = "lunar_pouch_crafter",
        atlas = "images/inventoryimages/lunar_pouch_smol.xml",
        image = "lunar_pouch_smol.tex"
    },
    { "CHARACTER" })

-- Wilson examine quotes (client-side only)
local wilson_describe = GLOBAL.STRINGS.CHARACTERS.WILSON and GLOBAL.STRINGS.CHARACTERS.WILSON.DESCRIBE
if wilson_describe then
    wilson_describe.SHADOW_POUCH = "The shadows have infused it with dark potential."
    wilson_describe.LUNAR_POUCH  = "It seems to slow the passage of time for whatever is inside."
end
----------------------------------------------------------------------------------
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
-- Survival
STRINGS.SKILLTREE.WILSON.WILSON_SURVIVAL_TITLE     = "I Will Survive"
STRINGS.SKILLTREE.WILSON.WILSON_SURVIVAL_DESC      =
"Attuning to a Meat Effigy costs no health. Respawn from a Meat Effigy with full health, hunger, and sanity."

----------------------------------------------------------------------------------
-- Beard helpers
----------------------------------------------------------------------------------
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


----------------------------------------------------------------------------------
-- Wilson PostInit
----------------------------------------------------------------------------------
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

----------------------------------------------------------------------------------
-- I Will Survive: free effigy attune + clear health penalty on effigy resurrection
AddPrefabPostInit("resurrectionstatue", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    local orig_cost = inst.components.attunable.onattunecostfn

    local function CostWrapper(effigy, player)
        if player and player.prefab == "wilson"
            and player.components.skilltreeupdater
            and player.components.skilltreeupdater:IsActivated("wilson_survival") then
            return true
        end
        return orig_cost and orig_cost(effigy, player)
    end

    inst.components.attunable:SetOnAttuneCostFn(CostWrapper)

    -- onbuilt temporarily clears and restores the cost fn; re-wrap after it does
    inst:ListenForEvent("onbuilt", function(effigy)
        orig_cost = inst.components.attunable.onattunecostfn
        inst.components.attunable:SetOnAttuneCostFn(CostWrapper)
    end)

    inst:ListenForEvent("activateresurrection", function(effigy, player)
        if player and player:IsValid() and player.prefab == "wilson" then
            local stu = player.components.skilltreeupdater
            if stu and stu:IsActivated("wilson_survival") then
                -- DoTaskInTime(0) so CommonActualRez runs first (resumes hunger/sanity)
                player:DoTaskInTime(0, function(player)
                    if not player:IsValid() then return end
                    if player.components.health then
                        player.components.health:SetCurrentHealth(player.components.health:GetMaxWithPenalty())
                    end
                    if player.components.hunger then
                        player.components.hunger:SetPercent(1)
                    end
                    if player.components.sanity then
                        player.components.sanity:SetPercent(1)
                    end
                end)
            end
        end
    end)
end)
----------------------------------------------------------------------------------
-- Skill tree registration
----------------------------------------------------------------------------------
local SkillTreeDefs   = require("prefabs/skilltree_defs")
local BuildSkillsData = require("prefabs/skilltree_wilson_rework")
local data            = BuildSkillsData(SkillTreeDefs.FN)
SkillTreeDefs.CreateSkillTreeFor("wilson", data.SKILLS)
SkillTreeDefs.SKILLTREE_ORDERS["wilson"] = data.ORDERS

----------------------------------------------------------------------------------
-- Allegiance abilities
----------------------------------------------------------------------------------
AddPrefabPostInit("nightmare_timepiece", function(inst)
    -- hide_percentage suppresses fueled's "0% fuel" text (itemtile:SetPercent checks this tag).
    -- Outside ismastersim so the client entity has it in both solo and multiplayer.
    inst:AddTag("hide_percentage")

    if not GLOBAL.TheWorld.ismastersim then return end

    -- rechargeable added upfront so ItemTile creates rechargeframe on construction.
    -- Fully charged (100%) = display hidden. After Discharge(480): 0%→100% Wanda-style radial.
    inst:AddComponent("rechargeable")
    inst.components.rechargeable.onchargedfn = function()
        if inst._peace_owner and inst._peace_owner:IsValid() then
            inst._peace_owner:RemoveTag("shadowdominance")
            inst._peace_owner:RemoveTag("inherentshadowdominance")
            inst._peace_owner:RemoveTag("wilson_shadow_peace_active")
            if inst._peace_owner.components.talker then
                inst._peace_owner.components.talker:Say("The Queen grows restless again.")
            end
        end
        inst._peace_owner = nil
    end

    inst:ListenForEvent("onputininventory", function(inst, owner)
        if inst.components.rechargeable:IsCharged() then return end
        if not owner:HasTag("player_shadow_aligned") then return end
        if inst._peace_owner and inst._peace_owner ~= owner and inst._peace_owner:IsValid() then
            inst._peace_owner:RemoveTag("shadowdominance")
            inst._peace_owner:RemoveTag("inherentshadowdominance")
            inst._peace_owner:RemoveTag("wilson_shadow_peace_active")
        end
        owner:AddTag("shadowdominance")
        owner:AddTag("inherentshadowdominance")
        owner:AddTag("wilson_shadow_peace_active")
        inst._peace_owner = owner
    end)

    inst:ListenForEvent("ondropped", function(inst)
        local owner = inst._peace_owner
        if not owner or not owner:IsValid() then return end
        inst._peace_owner = nil

        -- Only remove the effect if no other active medallion remains in inventory
        local has_other = owner.components.inventory ~= nil and
            owner.components.inventory:FindItem(function(item)
                return item ~= inst
                    and item.prefab == "nightmare_timepiece"
                    and item.components.rechargeable ~= nil
                    and not item.components.rechargeable:IsCharged()
            end) ~= nil

        if not has_other then
            owner:RemoveTag("shadowdominance")
            owner:RemoveTag("inherentshadowdominance")
            owner:RemoveTag("wilson_shadow_peace_active")
        end
    end)

    -- fueled (NIGHTMARE type): makes ADDFUEL action appear when holding horrorfuel.
    -- Same mechanism as applying a light bulb to a lantern. Confirmed working.
    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = GLOBAL.FUELTYPE.NIGHTMARE
    inst.components.fueled.accepting = true

    inst.components.fueled.TakeFuelItem = function(self, fuel_item, giver)
        -- Returning nil here is enough — vanilla ADDFUEL fn gives the item back automatically.
        if fuel_item.prefab ~= "horrorfuel" then return end
        if not giver or not giver:HasTag("player_shadow_aligned") then return end

        if not inst.components.rechargeable:IsCharged() then
            if giver.components.talker then
                giver.components.talker:Say("The Queen is still satisfied.")
            end
            return
        end

        fuel_item:Remove()
        inst.components.rechargeable:Discharge(480)

        giver:AddTag("shadowdominance")
        giver:AddTag("inherentshadowdominance")
        giver:AddTag("wilson_shadow_peace_active")
        inst._peace_owner = giver

        local x, y, z = giver.Transform:GetWorldPosition()
        local fx = GLOBAL.SpawnPrefab("statue_transition_2")
        if fx then fx.Transform:SetPosition(x, y, z) end
        if giver.components.talker then
            giver.components.talker:Say("The Queen is satisfied... for now.")
        end
        return true
    end
end)

AddPrefabPostInit("moondial", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    inst:AddComponent("trader")

    inst.components.trader:SetAcceptTest(function(inst, item, giver, count)
        return item.prefab == "purebrilliance"
            and giver ~= nil
            and giver:HasTag("player_lunar_aligned")
            and GLOBAL.TheWorld.state.moonphase ~= "full"
    end)

    inst.components.trader:SetOnAccept(function(inst, giver, item, count)
        GLOBAL.TheWorld:PushEvent("ms_setmoonphase", { moonphase = "full" })

        local x, y, z = inst.Transform:GetWorldPosition()
        local fx = GLOBAL.SpawnPrefab("statue_transition_2")
        if fx then fx.Transform:SetPosition(x, y, z) end
        if inst.SoundEmitter then
            inst.SoundEmitter:PlaySound("dontstarve/common/together/moondial/fill")
        end

        if giver.components.talker then
            giver.components.talker:Say("The Moon heeds my call.")
        end
    end)

    inst.components.trader:SetOnRefuse(function(inst, giver, item)
        if not giver or not giver.components.talker then return end
        if item.prefab ~= "purebrilliance" then
            giver.components.talker:Say("The Moon God has rejected the offering.")
        elseif GLOBAL.TheWorld.state.moonphase == "full" then
            giver.components.talker:Say("The moon is already full.")
        end
    end)
end)

