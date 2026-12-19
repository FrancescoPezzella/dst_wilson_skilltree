local STRINGS    = GLOBAL.STRINGS
local Ingredient = GLOBAL.Ingredient

-- Transmutaties achter de shadow- of lunar-skill
STRINGS.RECIPE_DESC.TRANSMUTE_HORRORFUEL_FROM_NIGHTMAREFUEL    = "Transmute Nightmare Fuel into Pure Horror."
STRINGS.RECIPE_DESC.TRANSMUTE_MOONGLASS_CHARGED_FROM_MOONGLASS = "Transmute Moon Shards into Infused Moon Shards."
-- Opnieuw aangemaakt (geen SetIngredients) voor de juiste volgorde in het craftingmenu, zie CLAUDE.md.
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

----------------------------------------------------------------------------------
-- Vaardigheden van Allegiance
----------------------------------------------------------------------------------
AddPrefabPostInit("nightmare_timepiece", function(inst)
    -- hide_percentage verbergt de tekst "0% fuel" van fueled (itemtile:SetPercent controleert deze tag).
    -- Buiten ismastersim, zodat de client-entiteit hem ook heeft, zowel solo als in multiplayer.
    inst:AddTag("hide_percentage")

    if not GLOBAL.TheWorld.ismastersim then return end

    -- rechargeable staat er vanaf het begin op, zodat ItemTile meteen rechargeframe aanmaakt.
    -- Volledig opgeladen (100%) = niets zichtbaar. Na Discharge(480): cirkel van 0% naar 100%, zoals bij Wanda.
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

        -- Effect alleen weghalen als er geen ander actief medaillon in de inventaris zit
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

    -- fueled (type NIGHTMARE): laat de actie ADDFUEL verschijnen als je horrorfuel vasthoudt.
    -- Zelfde mechanisme als een light bulb in een lantaarn. Werkt, getest.
    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = GLOBAL.FUELTYPE.NIGHTMARE
    inst.components.fueled.accepting = true

    inst.components.fueled.TakeFuelItem = function(self, fuel_item, giver)
        -- nil teruggeven is genoeg: de vanilla-functie van ADDFUEL geeft het item vanzelf terug.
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
