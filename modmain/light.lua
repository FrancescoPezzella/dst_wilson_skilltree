local STRINGS    = GLOBAL.STRINGS
local EQUIPSLOTS = GLOBAL.EQUIPSLOTS
local Ingredient = GLOBAL.Ingredient
local AllRecipes = GLOBAL.AllRecipes

STRINGS.SKILLTREE.PANELS.LIGHT                       = "LIGHT"

STRINGS.SKILLTREE.WILSON.WILSON_TORCH_3_TITLE        = "Torch Specialist"
STRINGS.SKILLTREE.WILSON.WILSON_TORCH_3_DESC         = "Wilson's torches burn 100% longer and emit a greatly expanded light radius."
-- Factor 0.5 = brandt op halve snelheid = 2x zo lang = 100% langer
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
-- Hulpfuncties voor licht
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

-- Fakkel gooien: dubbele afstand en halve brandsnelheid na het gooien (heeft een grappig, onbedoeld neveneffect)
-- Torch Specialist: grotere straal (waarde van TUNING.SKILLS.WILSON_TORCH_6) als wilson_torch_3 actief is,
-- omdat we maar één skill gebruiken maar beide vanilla-effecten willen.
AddPrefabPostInit("torch", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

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

        -- Wordt vermenigvuldigd met de modifier "wilsonskill" die vanilla in OnThrown zet
        if has_skill and inst.components.fueled then
            inst.components.fueled.rate_modifiers:SetModifier(inst, 0.5, "wilson_torch_7")
        end

        -- Grotere straal voor Torch Specialist (IgniteTossed is al geweest, dus nu de helderheid overschrijven)
        local stu = attacker and attacker.components.skilltreeupdater
        if stu and stu:IsActivated("wilson_torch_3") and inst.fires then
            for _, fx in ipairs(inst.fires) do
                fx:SetLightRange(GLOBAL.TUNING.SKILLS.WILSON_TORCH_6)
            end
        end
    end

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

    -- Bij uitrusten: eerst draait RefreshAttunedSkills van vanilla (helderheid 1, want torch_6 bestaat
    -- niet als skill), daarna komt "equipped" en zetten wij de straal van torch_6.
    inst:ListenForEvent("equipped", function(inst, data)
        ApplyTorch3Radius(data.owner)
    end)

    -- Bij een skillwijziging: de vanilla-callback uitbreiden met onze straal.
    local orig_refresh = inst._onskillrefresh
    inst._onskillrefresh = function(owner)
        orig_refresh(owner)
        ApplyTorch3Radius(owner)
    end
end)

AddPrefabPostInit("wilson", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    -- Events voor de snelheidsbonus van licht
    inst:ListenForEvent("equip", function(inst) RefreshLightSpeedBuff(inst) end)
    inst:ListenForEvent("unequip", function(inst) RefreshLightSpeedBuff(inst) end)
    inst:ListenForEvent("wilson_light_skill_changed", function(inst)
        RefreshLightSpeedBuff(inst)
    end)

    -- Bijvulbonus via het component fuelmaster
    if not inst.components.fuelmaster then
        inst:AddComponent("fuelmaster")
    end
    inst.components.fuelmaster:SetBonusFn(WilsonLightRefuelBonus)

    -- Efficient Illumination: halveer bij het bouwen de ingrediënten van lichtrecepten.
    -- De client-patch van IngredientMod hieronder regelt apart wat de UI toont.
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

    -- Uitgesteld, zodat de opgeslagen data van de componenten eerst geladen is.
    inst:DoTaskInTime(0, function(inst)
        RefreshLightSpeedBuff(inst)
    end)
end)

----------------------------------------------------------------------------------
-- Efficient Illumination (client): patch IngredientMod zodat het craftingmenu alleen bij lichtrecepten de helft toont.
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

            -- Patch IngredientMod één keer op de builder-replica. Daarna geeft elke
            -- aanroep van builder:IngredientMod() 0.5 terug zolang er een lichtrecept
            -- geselecteerd is. Dat dekt zowel het getoonde aantal als de knopcontrole.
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
