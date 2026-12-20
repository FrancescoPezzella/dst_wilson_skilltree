-- Item details:
-- Better backpack with 12 slots, not flammable, but food rots 50 % quicker. When something rots in the back it spawns nightmare fuel instead of rot

local assets = {
    Asset("ATLAS", "images/shadow_pouch.xml"),
    Asset("IMAGE", "images/shadow_pouch.tex"),
    Asset("ATLAS", "images/inventoryimages/shadow_pouch_smol.xml"),
    Asset("IMAGE", "images/inventoryimages/shadow_pouch_smol.tex"),
    Asset("ANIM", "anim/shadow_pouch.zip")
}

-- Anything that would turn into Rot turns into Nightmare Fuel instead. Items that turn into something else
-- (fermented Growth Formula, Moon Shards, Spoiled Fish...) keep their normal result.
-- Vanilla reads onperishreplacement right after this event, and handles the stack size and the slot.
local function OnItemPerished(item)
    local perishable = item.components.perishable
    if perishable.onperishreplacement == "spoiled_food" then
        perishable.onperishreplacement = "nightmarefuel"
    end
end

-- Also fires for the saved items when the world is loaded.
local function OnItemGet(inst, data)
    if data and data.item and data.item.components.perishable then
        inst:ListenForEvent("perished", OnItemPerished, data.item)
    end
end

local function OnItemLose(inst, data)
    if data and data.prev_item then
        inst:RemoveEventCallback("perished", OnItemPerished, data.prev_item)
    end
end

local function SetShadowPouch()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("shadow_pouch")
    inst.AnimState:SetBuild("shadow_pouch")
    inst.AnimState:PlayAnimation("idle")

    -- 64 x 64 pixels is too tiny apparently
    inst.AnimState:SetScale(1.5, 1.5, 1.5)

    inst:AddTag("shadow_pouch")
    inst:AddTag("backpack") -- This makes it behave like other backpacks
    inst:AddTag("spoiler")  -- This makes food spoil quicker
    -- Intended, a cool side effect: vanilla uses this tag for shadow creatures, so Gestalts flee from
    -- a pouch on the ground.
    inst:AddTag("shadow")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("equippable")
    inst:AddComponent("container")
    inst:AddComponent("inventoryitem")

    -- Inventory item setup
    inst.components.inventoryitem.imagename = "shadow_pouch_smol"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/shadow_pouch_smol.xml"

    MakeInventoryPhysics(inst)

    inst.components.inventoryitem.cangoincontainer = false

    inst.components.equippable.equipslot = EQUIPSLOTS.BODY

    -- Listen to container events
    inst:ListenForEvent("itemget", OnItemGet)
    inst:ListenForEvent("itemlose", OnItemLose)

    -- Backpack functionality
    inst.components.equippable:SetOnEquip(function(inst, owner)
        -- Known: anim/shadow_pouch.zip has no "backpack" symbol, so the pouch isn't visible on the player's back.
        owner.AnimState:OverrideSymbol("swap_body", "shadow_pouch", "backpack")
        owner.AnimState:Show("BACKPACK")
        inst.components.container:Open(owner)
    end)

    inst.components.equippable:SetOnUnequip(function(inst, owner)
        owner.AnimState:ClearOverrideSymbol("swap_body")
        owner.AnimState:Hide("BACKPACK")
        inst.components.container:Close(owner)
    end)

    inst.components.container.canbeopened = true

    -- Reusing Piggy Back's 12 slots to make it work
    inst.components.container:WidgetSetup("piggyback")

    return inst
end

return Prefab("shadow_pouch", SetShadowPouch, assets)
