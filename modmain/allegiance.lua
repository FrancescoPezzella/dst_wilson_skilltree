local STRINGS    = GLOBAL.STRINGS
local Ingredient = GLOBAL.Ingredient

-- Allegiance transmutes (skill-gated by shadow / lunar allegiance)
STRINGS.RECIPE_DESC.TRANSMUTE_HORRORFUEL_FROM_NIGHTMAREFUEL    = "Transmute Nightmare Fuel into Pure Horror."
STRINGS.RECIPE_DESC.TRANSMUTE_MOONGLASS_CHARGED_FROM_MOONGLASS = "Transmute Moon Shards into Infused Moon Shards."
-- Recreated (not SetIngredients) to fix crafting-menu order: recipes are listed in creation order.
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

STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_SHADOW_DESC =
    "The Queen will reward your loyalty with the secrets of Shadow Transmutation. " ..
    "Give Pure Horror to the Shadow Queen through a Thulecite Medallion to temporarily satisfy her desire and call of the shadows."
STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_LUNAR_DESC  =
    "The Cryptic Founder will reward your curiosity with the secrets of Lunar Transmutation. " ..
    "Offer Pure Brilliance to the Moon God through his portal (the Moon Dial) to fight against the darkness."

-- Spoken lines. GENERIC is Wilson's own speech; other characters fall back to it.
local SPEECH = STRINGS.CHARACTERS.GENERIC
SPEECH.ANNOUNCE_QUEEN_RESTLESS        = "The Queen grows restless again."
SPEECH.ANNOUNCE_QUEEN_STILL_SATISFIED = "The Queen is still satisfied."
SPEECH.ANNOUNCE_QUEEN_SATISFIED       = "The Queen is satisfied... for now."
SPEECH.ANNOUNCE_MOON_CALLED           = "The Moon heeds my call."
SPEECH.ANNOUNCE_MOON_REJECTED         = "The Moon God has rejected the offering."
SPEECH.ANNOUNCE_MOON_ALREADY_FULL     = "The moon is already full."

----------------------------------------------------------------------------------
-- Allegiance abilities
----------------------------------------------------------------------------------
local function IsActiveMedallion(item)
    return item.prefab == "nightmare_timepiece"
        and item.components.rechargeable ~= nil
        and not item.components.rechargeable:IsCharged()
end

local function GrantPeace(medallion, owner)
    owner:AddTag("shadowdominance")
    owner:AddTag("inherentshadowdominance")
    owner:AddTag("wilson_shadow_peace_active")
    medallion._peace_owner = owner
end

-- Returns whether the owner really lost the effect.
local function RevokePeace(medallion)
    local owner = medallion._peace_owner
    medallion._peace_owner = nil
    if not owner or not owner:IsValid() then return false end

    local inventory = owner.components.inventory
    -- Another active medallion only counts if it protects this player too: one that was picked up
    -- straight into a backpack has no owner, so it would never end the effect.
    if inventory and inventory:FindItem(function(item)
            return item ~= medallion and item._peace_owner == owner and IsActiveMedallion(item)
        end) then
        return false
    end

    owner:RemoveTag("inherentshadowdominance")
    owner:RemoveTag("wilson_shadow_peace_active")
    -- The Bone Helm gives the same tag, so leave it alone while one is worn.
    if not (inventory and inventory:EquipHasTag("shadowdominance")) then
        owner:RemoveTag("shadowdominance")
    end
    return true
end

-- Every shadow-aligned character can use the medallion, not just Wilson.
AddPlayerPostInit(function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    -- Tags aren't saved, and the inventory loads before the skills do.
    inst:ListenForEvent("ms_skilltreeinitialized", function(inst)
        if not inst:HasTag("player_shadow_aligned") or not inst.components.inventory then return end
        for _, medallion in ipairs(inst.components.inventory:FindItems(IsActiveMedallion)) do
            GrantPeace(medallion, inst)
        end
    end)

    -- Taking off the Bone Helm removes the tag, even while the medallion is active.
    -- The task is vanilla's: it suspends the tag for a while after attacking a shadow creature.
    inst:ListenForEvent("unequip", function(inst)
        if inst:HasTag("wilson_shadow_peace_active") and inst._shadowdsubmissive_task == nil then
            inst:AddTag("shadowdominance")
        end
    end)
end)

AddPrefabPostInit("nightmare_timepiece", function(inst)
    -- hide_percentage suppresses fueled's "0% fuel" text (itemtile:SetPercent checks this tag).
    -- Outside ismastersim so the client entity has it in both solo and multiplayer.
    inst:AddTag("hide_percentage")

    if not GLOBAL.TheWorld.ismastersim then return end

    -- rechargeable added upfront so ItemTile creates rechargeframe on construction.
    -- Fully charged (100%) = display hidden. After Discharge(480): 0%→100% Wanda-style radial.
    inst:AddComponent("rechargeable")
    inst.components.rechargeable.onchargedfn = function()
        local owner = inst._peace_owner
        if RevokePeace(inst) and owner.components.talker then
            owner.components.talker:Say(GLOBAL.GetString(owner, "ANNOUNCE_QUEEN_RESTLESS"))
        end
    end

    inst:ListenForEvent("onputininventory", function(inst, owner)
        if inst.components.rechargeable:IsCharged() then return end
        if not owner:HasTag("player_shadow_aligned") then return end
        if inst._peace_owner ~= owner then RevokePeace(inst) end
        GrantPeace(inst, owner)
    end)

    inst:ListenForEvent("ondropped", RevokePeace)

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
                giver.components.talker:Say(GLOBAL.GetString(giver, "ANNOUNCE_QUEEN_STILL_SATISFIED"))
            end
            return
        end

        fuel_item:Remove()
        inst.components.rechargeable:Discharge(480)

        GrantPeace(inst, giver)

        local x, y, z = giver.Transform:GetWorldPosition()
        local fx = GLOBAL.SpawnPrefab("statue_transition_2")
        if fx then fx.Transform:SetPosition(x, y, z) end
        if giver.components.talker then
            giver.components.talker:Say(GLOBAL.GetString(giver, "ANNOUNCE_QUEEN_SATISFIED"))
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
            giver.components.talker:Say(GLOBAL.GetString(giver, "ANNOUNCE_MOON_CALLED"))
        end
    end)

    inst.components.trader:SetOnRefuse(function(inst, giver, item)
        if not giver or not giver.components.talker then return end
        if item.prefab ~= "purebrilliance" then
            giver.components.talker:Say(GLOBAL.GetString(giver, "ANNOUNCE_MOON_REJECTED"))
        elseif GLOBAL.TheWorld.state.moonphase == "full" then
            giver.components.talker:Say(GLOBAL.GetString(giver, "ANNOUNCE_MOON_ALREADY_FULL"))
        end
    end)
end)
