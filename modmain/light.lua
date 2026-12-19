local STRINGS    = GLOBAL.STRINGS
local EQUIPSLOTS = GLOBAL.EQUIPSLOTS
local Ingredient = GLOBAL.Ingredient
local AllRecipes = GLOBAL.AllRecipes

STRINGS.SKILLTREE.PANELS.LIGHT                       = "LIGHT"

STRINGS.SKILLTREE.WILSON.WILSON_TORCH_3_TITLE        = "Torch Specialist"
STRINGS.SKILLTREE.WILSON.WILSON_TORCH_3_DESC         = "Wilson's torches burn 100% longer and emit a greatly expanded light radius."
-- Rate modifier 0.5 = burns at 50% speed = 2x duration = 100% longer
GLOBAL.TUNING.SKILLS.WILSON_TORCH_3                  = 0.5

STRINGS.SKILLTREE.WILSON.WILSON_TORCH_7_DESC         =
"Uses a scientifically formulated trajectory to always land right side up. Due to unknown reasons, Torches last twice as long when on the ground."

STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_LOCK_2_DESC    = "Unlock at least 1 Light skill to access these."
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_CRAFTING_TITLE = "Efficient Illumination"
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_CRAFTING_DESC  = "Light tab recipes cost 50% fewer resources."
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_REFUEL_TITLE   = "Masterful Refueling"
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_REFUEL_DESC    =
"Wilson refuels light sources (lanterns, campfires etc) 50 % more efficiently."
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_SPEED_TITLE    = "Light-Footed"
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_SPEED_DESC     =
"Wilson moves 10% faster while a light item is equipped in any slot (does not stack with multiple light items)."
----------------------------------------------------------------------------------
-- Light helpers
----------------------------------------------------------------------------------
local LIGHT_RECIPES_LOOKUP                         = {}
for _, name in ipairs({
    "lighter", "torch", "campfire", "portablefirepit_item", "firepit",
    "coldfire", "coldfirepit", "pumpkin_lantern", "minerhat", "molehat",
    "wx78module_nightvision", "lantern", "wx78module_light", "nightstick",
    "nightlight", "winona_spotlight", "winona_spotlight_item",
    "dragonflyfurnace", "mushroom_light", "mushroom_light2",
    "archive_resonator_item",
}) do
    LIGHT_RECIPES_LOOKUP[name] = true
end

local function RefreshLightSpeedBuff(inst)
    local stu = inst.components.skilltreeupdater
    local has_skill = stu and stu:IsActivated("wilson_light_speed")

    local has_light = false
    if has_skill and inst.components.inventory then
        local inv = inst.components.inventory
        for _, slot in ipairs({ EQUIPSLOTS.HANDS, EQUIPSLOTS.HEAD, EQUIPSLOTS.BODY }) do
            local item = inv:GetEquippedItem(slot)
            if item and LIGHT_RECIPES_LOOKUP[item.prefab] then
                has_light = true
                break
            end
        end
    end

    if inst.components.locomotor then
        if has_light then
            inst.components.locomotor:SetExternalSpeedMultiplier(inst, "wilson_light_speed", 1.10)
        else
            inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, "wilson_light_speed")
        end
    end
end

local function WilsonLightRefuelBonus(inst, item, target)
    local stu = inst.components.skilltreeupdater
    if stu and stu:IsActivated("wilson_light_refuel")
        and target and LIGHT_RECIPES_LOOKUP[target.prefab] then
        return 1.5
    end
    return 1
end

-- Torch Toss: halve the burn rate while the torch is on the ground, and double the launch speed. The torch
-- still lands on the same spot, but flies there in a much higher arc (a fun unintended side effect).
-- Torch Specialist: apply expanded radius (TUNING.SKILLS.WILSON_TORCH_6 value) when wilson_torch_3 is active,
-- since we only use one skill node but want both vanilla effects.
AddPrefabPostInit("torch", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    -- Stacks multiplicatively with the "wilsonskill" modifier of vanilla.
    local function SetTossBurnRate(on)
        if not inst.components.fueled then return end
        if on then
            inst.components.fueled.rate_modifiers:SetModifier(inst, 0.5, "wilson_torch_7")
        else
            inst.components.fueled.rate_modifiers:RemoveModifier(inst, "wilson_torch_7")
        end
    end

    local cp = inst.components.complexprojectile
    local orig_Launch = cp.Launch
    cp.Launch = function(self, targetPos, attacker, owningweapon)
        local has_skill = attacker
            and attacker.components.skilltreeupdater
            and attacker.components.skilltreeupdater:IsActivated("wilson_torch_7")

        local orig_speed = self.horizontalSpeed
        if has_skill then
            self.horizontalSpeed = orig_speed * 2
        end

        orig_Launch(self, targetPos, attacker, owningweapon)

        self.horizontalSpeed = orig_speed

        -- inst.thrower is set by vanilla OnThrown. Vanilla saves it with the torch and clears it on pickup,
        -- so storing our effects in it keeps them when the world is loaded again.
        if has_skill then
            SetTossBurnRate(true)
            if inst.thrower then inst.thrower.wilson_torch_7 = true end
        end

        -- Apply expanded radius for Torch Specialist (IgniteTossed already ran, override brightness now)
        local stu = attacker and attacker.components.skilltreeupdater
        if stu and stu:IsActivated("wilson_torch_3") then
            if inst.thrower then inst.thrower.brightnessmod = GLOBAL.TUNING.SKILLS.WILSON_TORCH_6 end
            for _, fx in ipairs(inst.fires or {}) do
                fx:SetLightRange(GLOBAL.TUNING.SKILLS.WILSON_TORCH_6)
            end
        end
    end

    -- Vanilla OnLoad already restores the radius from inst.thrower.
    local orig_OnLoad = inst.OnLoad
    inst.OnLoad = function(inst, ...)
        if orig_OnLoad then orig_OnLoad(inst, ...) end
        if inst.thrower and inst.thrower.wilson_torch_7 then SetTossBurnRate(true) end
    end

    -- Also fires when the torch is equipped straight from the ground.
    inst:ListenForEvent("onputininventory", function() SetTossBurnRate(false) end)

    local function ApplyTorch3Radius(owner)
        if owner
            and owner.components.skilltreeupdater
            and owner.components.skilltreeupdater:IsActivated("wilson_torch_3")
            and inst.fires then
            for _, fx in ipairs(inst.fires) do
                fx:SetLightRange(GLOBAL.TUNING.SKILLS.WILSON_TORCH_6)
            end
        end
    end

    -- On equip: vanilla RefreshAttunedSkills fires first (sets brightness to 1 since torch_6
    -- isn't a skill node), then "equipped" fires and we override to torch_6 radius value.
    inst:ListenForEvent("equipped", function(inst, data)
        ApplyTorch3Radius(data.owner)
    end)

    -- On skill change: wrap the vanilla refresh callback to also apply our radius.
    local orig_refresh = inst._onskillrefresh
    inst._onskillrefresh = function(owner)
        orig_refresh(owner)
        ApplyTorch3Radius(owner)
    end
end)

AddPrefabPostInit("wilson", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    -- Light speed buff listeners
    inst:ListenForEvent("equip", function(inst) RefreshLightSpeedBuff(inst) end)
    inst:ListenForEvent("unequip", function(inst) RefreshLightSpeedBuff(inst) end)
    inst:ListenForEvent("wilson_light_skill_changed", function(inst)
        RefreshLightSpeedBuff(inst)
    end)

    -- Light refuel bonus via fuelmaster component
    if not inst.components.fuelmaster then
        inst:AddComponent("fuelmaster")
    end
    inst.components.fuelmaster:SetBonusFn(WilsonLightRefuelBonus)

    -- Efficient Illumination: halve ingredient cost for light recipes at build time.
    -- The client-side IngredientMod patch below handles UI display separately.
    local function WithLightDiscount(recname, fn)
        local stu = inst.components.skilltreeupdater
        if recname and LIGHT_RECIPES_LOOKUP[recname]
            and stu and stu:IsActivated("wilson_light_crafting") then
            local recipe = AllRecipes[recname]
            if recipe and recipe.ingredients then
                local orig_ingredients = recipe.ingredients
                local discounted = {}
                for i, ing in ipairs(orig_ingredients) do
                    discounted[i] = Ingredient(ing.type, math.max(1, math.ceil(ing.amount * 0.5)))
                end
                recipe.ingredients = discounted
                local result = fn()
                recipe.ingredients = orig_ingredients
                return result
            end
        end
        return fn()
    end

    local orig_DoBuild = inst.components.builder.DoBuild
    inst.components.builder.DoBuild = function(self, recname, pt, rotation, skin)
        return WithLightDiscount(recname, function()
            return orig_DoBuild(self, recname, pt, rotation, skin)
        end)
    end

    local orig_BufferBuild = inst.components.builder.BufferBuild
    inst.components.builder.BufferBuild = function(self, recname)
        return WithLightDiscount(recname, function()
            return orig_BufferBuild(self, recname)
        end)
    end

    local orig_HasIngredients = inst.components.builder.HasIngredients
    inst.components.builder.HasIngredients = function(self, recipe)
        local recname = type(recipe) == "string" and recipe
            or (recipe ~= nil and recipe.name or nil)
        return WithLightDiscount(recname, function()
            return orig_HasIngredients(self, recipe)
        end)
    end

    -- Equipment loads before the skills do, and they then activate with fromload=true.
    inst:ListenForEvent("ms_skilltreeinitialized", RefreshLightSpeedBuff)
end)

----------------------------------------------------------------------------------
-- Efficient Illumination (client-side): patch IngredientMod to show halved amounts in the crafting UI for light recipes only.
----------------------------------------------------------------------------------
if not GLOBAL.TheNet:IsDedicated() then
    local _light_discount_for_selected = false

    AddClassPostConstruct("widgets/redux/craftingmenu_ingredients", function(self)
        local orig_SetRecipe = self.SetRecipe
        self.SetRecipe = function(self, recipe)
            local owner = self.owner
            local is_light = recipe ~= nil and LIGHT_RECIPES_LOOKUP[recipe.name]
            local has_skill = owner ~= nil
                and owner.components ~= nil
                and owner.components.skilltreeupdater ~= nil
                and owner.components.skilltreeupdater:IsActivated("wilson_light_crafting")

            _light_discount_for_selected = is_light and has_skill

            -- Patch IngredientMod on the builder replica once. After this, every
            -- call to builder:IngredientMod() returns 0.5 while a light recipe is
            -- selected, covering both the displayed amount and the button check.
            local builder_replica = owner ~= nil and owner.replica ~= nil and owner.replica.builder
            if builder_replica and not builder_replica._wilson_light_mod_patched then
                local orig_IngredientMod = builder_replica.IngredientMod
                builder_replica.IngredientMod = function(self)
                    if _light_discount_for_selected then return 0.5 end
                    return orig_IngredientMod(self)
                end
                builder_replica._wilson_light_mod_patched = true
            end

            return orig_SetRecipe(self, recipe)
        end
        if self.recipe ~= nil then
            self:SetRecipe(self.recipe)
        end
    end)
end
