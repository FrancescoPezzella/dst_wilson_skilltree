-- Server-side behavior, tested with a fake Wilson.
local T = {}

T["EQUIPSLOTS.BEARD is restored"] = function() assert_equal(EQUIPSLOTS.BEARD, "beard") end

T["Light-Footed only gives speed with the skill and a light"] = function()
    local w = new_wilson()
    w.equipment.hands = { prefab = "lantern" }
    w:PushEvent("equip")
    assert_equal(w.speed.wilson_light_speed, nil, "without skill")
    set_skill(w, "wilson_light_speed", true)
    assert_equal(w.speed.wilson_light_speed, 1.10, "with skill and lantern")
    w.equipment.hands = { prefab = "axe" }
    w:PushEvent("unequip")
    assert_equal(w.speed.wilson_light_speed, nil, "without light")
end

T["Light-Footed works right after loading"] = function()
    local w = new_wilson()
    w.equipment.hands = { prefab = "lantern" }
    w:PushEvent("equip")
    w.skills.wilson_light_speed = true
    tree.wilson_light_speed.onactivate(w, true)
    w:PushEvent("ms_skilltreeinitialized")
    assert_equal(w.speed.wilson_light_speed, 1.10)
end

T["Efficient Illumination halves the cost and restores it"] = function()
    Recipe2("torch", { Ingredient("cutgrass", 5), Ingredient("twigs", 1) }, TECH.NONE)
    local original = AllRecipes.torch.ingredients
    local with, without = new_wilson("wilson_light_crafting"), new_wilson()
    for _, fn in ipairs({ "DoBuild", "BufferBuild", "HasIngredients" }) do
        local cost = with.components.builder[fn](with.components.builder, "torch")
        assert_equal(cost[1].amount, 3, fn .. " grass")
        assert_equal(cost[2].amount, 1, fn .. " twigs")
        assert_equal(AllRecipes.torch.ingredients, original, fn .. " restores the recipe")
        assert_equal(without.components.builder[fn](without.components.builder, "torch"), original, fn .. " without skill")
    end
    AllRecipes.torch = nil
end

-- A torch that behaves like vanilla: OnThrown fills inst.thrower, OnLoad restores it.
local function new_torch()
    local torch = new_entity("torch")
    torch.components.fueled = { rate_modifiers = Modifiers() }
    torch.components.complexprojectile = {
        horizontalSpeed = 15,
        Launch = function(self, _, attacker)
            torch.launch_speed = self.horizontalSpeed
            torch.thrower = attacker and { fuelmod = 1, brightnessmod = 1 } or nil
        end,
    }
    torch._onskillrefresh = function() end
    torch.OnLoad = function(inst, data) inst.thrower = data.thrower end
    return apply_hooks(torch)
end

T["Efficient Illumination checks the real cost when building"] = function()
    Recipe2("firepit", { Ingredient("log", 8) }, TECH.NONE)
    local w = new_entity("wilson")
    w.components.builder = {
        HasIngredients = function() return AllRecipes.firepit.ingredients[1].amount end,
        DoBuild = function(self, _, pt, rotation, skin) return self:HasIngredients("firepit"), pt, rotation, skin end,
        BufferBuild = function(self) return self:HasIngredients("firepit") end,
    }
    w.components.skilltreeupdater = { IsActivated = function(_, id) return id == "wilson_light_crafting" end }
    apply_hooks(w)
    local builder = w.components.builder
    assert_equal(builder:HasIngredients("firepit"), 4, "HasIngredients")
    assert_equal(builder:BufferBuild("firepit"), 4, "BufferBuild")
    local cost, pt, rotation, skin = builder:DoBuild("firepit", "point", nil, "skin")
    assert_equal(cost, 4, "DoBuild")
    assert_equal(pt, "point", "position")
    assert_equal(rotation, nil, "rotation")
    assert_equal(skin, "skin", "all arguments and results are passed on")
    AllRecipes.firepit = nil
end

T["Efficient Illumination only discounts light recipes in the menu"] = function()
    Recipe2("torch", { Ingredient("cutgrass", 5) }, TECH.NONE)
    Recipe2("rope", { Ingredient("cutgrass", 3) }, TECH.NONE)
    AllRecipes.torch.ingredients[1].atlas = "icons.xml" -- drawn from the halved copy too
    local function Amount(name) return AllRecipes[name].ingredients[1].amount end
    for _, case in ipairs({ { new_wilson("wilson_light_crafting"), 3 }, { new_wilson(), 5 } }) do
        local owner, torch = case[1], case[2]
        local replica = { inst = owner, HasIngredients = function(_, recipe) return Amount(recipe.name or recipe) end }
        local menu = { owner = owner, SetRecipe = function(self, recipe)
            self.drawn, self.icon = Amount(recipe.name), recipe.ingredients[1].atlas
            self.rope = replica:HasIngredients("rope")
        end }
        hooks.class["components/builder_replica"][1](replica)
        hooks.class["widgets/redux/craftingmenu_ingredients"][1](menu)

        menu:SetRecipe(AllRecipes.torch)
        assert_equal(menu.drawn, torch, "torch drawn")
        assert_equal(menu.icon, "icons.xml", "icon")
        assert_equal(menu.rope, 3, "rope while the torch is selected")
        assert_equal(replica:HasIngredients("rope"), 3, "rope after selecting the torch")
        menu:SetRecipe(AllRecipes.rope)
        assert_equal(menu.drawn, 3, "rope drawn")
        assert_equal(replica:HasIngredients(AllRecipes.torch), torch, "torch while the rope is selected")
        assert_equal(Amount("torch"), 5, "recipe is restored")
    end
    AllRecipes.torch, AllRecipes.rope = nil, nil
end

T["Efficient Illumination restores the recipe after an error"] = function()
    Recipe2("torch", { Ingredient("cutgrass", 5) }, TECH.NONE)
    local broken = true
    local replica = { inst = new_wilson("wilson_light_crafting"), HasIngredients = function()
        if broken then error("menu error") end
        return AllRecipes.torch.ingredients[1].amount
    end }
    hooks.class["components/builder_replica"][1](replica)
    local ok, err = pcall(replica.HasIngredients, replica, "torch")
    assert_equal(ok, false, "the error is passed on")
    assert(tostring(err):find("menu error", 1, true), "original message is kept")
    assert_equal(AllRecipes.torch.ingredients[1].amount, 5, "recipe after the error")
    broken = false
    assert_equal(replica:HasIngredients("torch"), 3, "discount still works")
    assert_equal(AllRecipes.torch.ingredients[1].amount, 5, "recipe after the next call")
    AllRecipes.torch = nil
end

T["Torch Toss only saves fuel on the ground"] = function()
    local torch = new_torch()
    local rate = torch.components.fueled.rate_modifiers.values
    torch.components.complexprojectile:Launch({}, new_wilson())
    assert_equal(rate.wilson_torch_7, nil, "without skill")

    torch.components.complexprojectile:Launch({}, new_wilson("wilson_torch_7", "wilson_torch_3"))
    assert_equal(torch.launch_speed, 30, "launch speed")
    assert_equal(torch.components.complexprojectile.horizontalSpeed, 15, "speed is restored")
    assert_equal(rate.wilson_torch_7, 0.5, "on the ground")

    local loaded = new_torch()
    loaded:OnLoad({ thrower = torch.thrower })
    assert_equal(loaded.components.fueled.rate_modifiers.values.wilson_torch_7, 0.5, "on the ground after loading")
    assert_equal(loaded.thrower.brightnessmod, TUNING.SKILLS.WILSON_TORCH_6, "radius after loading")

    torch:PushEvent("onputininventory", {})
    assert_equal(rate.wilson_torch_7, nil, "after picking it up")
end

T["Masterful Refueling only applies to light sources"] = function()
    local w = new_wilson("wilson_light_refuel")
    local bonus = w.components.fuelmaster.bonusfn
    assert_equal(bonus(w, {}, { prefab = "lantern" }), 1.5, "lantern")
    assert_equal(bonus(w, {}, { prefab = "axe" }), 1, "axe")
    local without = new_wilson()
    assert_equal(without.components.fuelmaster.bonusfn(without, {}, { prefab = "lantern" }), 1, "without skill")
end

T["Beast of a Man follows the beard length"] = function()
    local w = new_wilson("wilson_beard_beast")
    local values = w.components.combat.externaldamagetakenmultipliers.values
    for _, case in ipairs({ { 0, nil }, { 1, 0.975 }, { 3, 0.95 }, { 9, 0.925 } }) do
        w.components.beard.bits = case[1]
        w:PushEvent("wilson_beard_bits_changed")
        assert_equal(values.wilson_beard_beast, case[2], case[1] .. " bits")
    end
    set_skill(w, "wilson_beard_beast", false)
    assert_equal(values.wilson_beard_beast, nil, "after removing the skill")
end

T["Clean Shaven gives 40 extra sanity"] = function()
    local with, without = new_wilson("wilson_beard_shaved"), new_wilson()
    with:PushEvent("shaved")
    without:PushEvent("shaved")
    assert_equal(with.components.sanity.delta, 40, "with skill")
    assert_equal(without.components.sanity.delta, 0, "without skill")
end

-- The server (bonuses) and the tree (UI) must always give the same answer.
T["Scientist and Survivalist: server and tree agree"] = function()
    local sci, sur = {}, {}
    for _, id in ipairs(sorted_keys(tree)) do
        if table.contains(tree[id].tags or {}, "scientist") then sci[#sci + 1] = id end
        if table.contains(tree[id].tags or {}, "survivalist") then sur[#sur + 1] = id end
    end
    for _, affinity in ipairs({ false, "wilson_allegiance_shadow", "wilson_allegiance_lunar" }) do
        for a = 0, #sci do
            for b = 0, #sur do
                local w = new_wilson()
                for i = 1, a do w.skills[sci[i]] = true end
                for i = 1, b do w.skills[sur[i]] = true end
                if affinity then w.skills[affinity] = true end
                w:PushEvent("ms_skilltreeinitialized")

                local diff = a * 1.5 - b
                if affinity and diff ~= 0 then diff = diff + (diff > 0 and 1 or -1) end
                local expected = diff >= 3 and "scientist" or diff <= -3 and "survivalist" or nil
                local case = ("%d sci, %d sur, %s"):format(a, b, tostring(affinity))
                assert_equal(w._wilson_alignment, expected, "server " .. case)
                for _, side in ipairs({ "scientist", "survivalist" }) do
                    assert_equal(tree["wilson_inclination_" .. side].lock_open("wilson", w.skills), expected == side,
                        "tree " .. side .. " " .. case)
                end
                local bonus = expected == "survivalist" and 25 or 0
                assert_equal(w.components.health.maxhealth, 150 + bonus, "health " .. case)
                assert_equal(w.components.hunger.max, 150 + bonus, "hunger " .. case)
                assert_equal(w.components.sanity.max, 200 + bonus, "sanity " .. case)
            end
        end
    end
end

local SURVIVALIST = { "wilson_torch_3", "wilson_torch_7", "wilson_beard_3" }

local function set_stats(w, health, hunger, sanity)
    w.components.health.currenthealth, w.components.hunger.current, w.components.sanity.current = health, hunger, sanity
end

local function check_stats(w, health, hunger, sanity, what)
    assert_equal(w.components.health.currenthealth, health, what .. ": health")
    assert_equal(w.components.hunger.current, hunger, what .. ": hunger")
    assert_equal(w.components.sanity.current, sanity, what .. ": sanity")
end

T["Survivalist keeps the same stats when loading"] = function()
    local w = new_wilson(unpack(SURVIVALIST))
    w:PushEvent("ms_skilltreeinitialized")
    for _, case in ipairs({ { 40, 60, 80 }, { 170, 160, 225 }, { 175, 175, 225 } }) do
        set_stats(w, unpack(case))
        local data = {}
        w:OnSave(data)

        -- Vanilla caps the stats at the maximum without the bonus, then activates the skills one by one.
        local loaded = new_wilson()
        set_stats(loaded, math.min(case[1], 150), math.min(case[2], 150), math.min(case[3], 200))
        loaded:OnLoad(data)
        local early = {}
        loaded:OnSave(early) -- saved again before the skills are there
        for _, id in ipairs(SURVIVALIST) do set_skill(loaded, id, true) end
        loaded:PushEvent("ms_skilltreeinitialized")
        check_stats(loaded, case[1], case[2], case[3], "loaded")
        for k, v in pairs(data.wilson_survivalist_stats) do
            assert_equal(early.wilson_survivalist_stats[k], v, "saved early: " .. k)
        end
    end
end

T["Survivalist does not heal, and losing it caps the stats"] = function()
    local w = new_wilson()
    w:PushEvent("ms_skilltreeinitialized")
    set_stats(w, 40, 60, 80)
    for _, id in ipairs(SURVIVALIST) do set_skill(w, id, true) end
    assert_equal(w._wilson_alignment, "survivalist")
    check_stats(w, 40, 60, 80, "gained")
    set_stats(w, 175, 175, 225)
    set_skill(w, "wilson_beard_3", false)
    check_stats(w, 150, 150, 200, "lost")
end

T["Scientist duplicates items, but not transmutations"] = function()
    local w = new_wilson("wilson_alchemy_1", "wilson_alchemy_2")
    w:PushEvent("ms_skilltreeinitialized")
    assert_equal(w._wilson_alignment, "scientist")
    local real_random = math.random
    math.random = function() return 0 end
    SpawnPrefab = function(prefab) return { prefab = prefab } end
    w:PushEvent("builditem", { recipe = { name = "transmute_log" }, item = { prefab = "log" } })
    assert_equal(#w.received, 0, "transmutation")
    w:PushEvent("builditem", { recipe = { name = "axe" }, item = { prefab = "axe" } })
    assert_equal(#w.received, 1, "regular recipe")
    assert_equal(w.components.sanity.delta, -10, "sanity")
    math.random = real_random
end

local function new_medallion(owner, active)
    local medallion = apply_hooks(new_entity("nightmare_timepiece"))
    medallion.components.rechargeable.charged = not active
    table.insert(owner.received, medallion)
    medallion:PushEvent("onputininventory", owner)
    return medallion
end

local function expire(medallion)
    medallion.components.rechargeable.charged = true
    medallion.components.rechargeable.onchargedfn(medallion)
end

local function check_peace(w, dominance, peace, what)
    assert_equal(w:HasTag("shadowdominance"), dominance, what .. ": shadowdominance")
    assert_equal(w:HasTag("inherentshadowdominance"), peace, what .. ": inherentshadowdominance")
    assert_equal(w:HasTag("wilson_shadow_peace_active"), peace, what .. ": peace")
end

T["Thulecite Medallion still protects after loading"] = function()
    local w = new_wilson()
    local medallion = new_medallion(w, true) -- the inventory loads before the skills
    check_peace(w, false, false, "before the skills")
    w:PushEvent("ms_skilltreeinitialized")
    check_peace(w, false, false, "without shadow affinity")
    w:AddTag("player_shadow_aligned")
    w:PushEvent("ms_skilltreeinitialized")
    check_peace(w, true, true, "loaded")
    expire(medallion)
    check_peace(w, false, false, "expired")
    w:PushEvent("ms_skilltreeinitialized")
    check_peace(w, false, false, "loaded without an active medallion")
end

T["Thulecite Medallion can be refilled while it is active"] = function()
    local w = new_wilson()
    w:AddTag("player_shadow_aligned")
    local said
    w.components.talker = { Say = function(_, line) said = line end }
    w.Transform = { GetWorldPosition = function() return 0, 0, 0 end }
    local medallion = new_medallion(w, false)
    local time_left
    medallion.components.rechargeable.Discharge = function(self, time) self.charged, time_left = false, time end
    local function Refill(prefab)
        local fuel, used = new_entity(prefab), false
        fuel.Remove = function() used = true end
        local accepted = medallion.components.fueled:TakeFuelItem(fuel, w)
        assert_equal(accepted == true, used, "only accepted fuel is used up")
        return used
    end
    local spawn = SpawnPrefab
    SpawnPrefab = function() end

    assert_equal(Refill("horrorfuel"), true, "first Pure Horror")
    assert_equal(said, "The Queen is satisfied... for now.")
    time_left = 1
    assert_equal(Refill("horrorfuel"), true, "Pure Horror while active")
    assert_equal(time_left, 480, "timer starts over")
    assert_equal(said, "The Queen is still satisfied.")
    check_peace(w, true, true, "after the refill")
    assert_equal(Refill("nightmarefuel"), false, "other fuel")
    expire(medallion)
    check_peace(w, false, false, "expired after the refill")
    SpawnPrefab = spawn
end

T["Thulecite Medallion in a backpack doesn't make the protection permanent"] = function()
    local w = new_wilson()
    w:AddTag("player_shadow_aligned")
    local carried = new_medallion(w, true)
    -- Picked up straight into the backpack: the backpack is the owner, so it never protected the player.
    local in_backpack = apply_hooks(new_entity("nightmare_timepiece"))
    in_backpack.components.rechargeable.charged = false
    table.insert(w.received, in_backpack)
    in_backpack:PushEvent("onputininventory", new_entity("backpack"))
    expire(carried)
    check_peace(w, false, false, "carried medallion expired")
end

T["Thulecite Medallion and Bone Helm don't disable each other"] = function()
    local w = new_wilson()
    w:AddTag("player_shadow_aligned")
    local first, second = new_medallion(w, true), new_medallion(w, true)
    expire(first)
    check_peace(w, true, true, "second medallion is still active")

    w.equipment.head = new_entity("skeletonhat")
    w.equipment.head:AddTag("shadowdominance")
    w.equipment.head = nil
    w:RemoveTag("shadowdominance") -- vanilla does this when the helm comes off
    w:PushEvent("unequip")
    check_peace(w, true, true, "helm taken off")

    w.equipment.head = new_entity("skeletonhat")
    w.equipment.head:AddTag("shadowdominance")
    second:PushEvent("ondropped")
    check_peace(w, true, false, "dropped while wearing the helm")
end

T["Shadow Pouch only turns Rot into Nightmare Fuel"] = function()
    local pouch = new_pouch("shadow_pouch")
    local function Perish(replacement, removed)
        local item = new_entity("item")
        item.components.perishable = { onperishreplacement = replacement }
        pouch:PushEvent("itemget", { item = item })
        if removed then pouch:PushEvent("itemlose", { prev_item = item }) end
        item:PushEvent("perished")
        return item.components.perishable.onperishreplacement
    end
    assert_equal(Perish("spoiled_food"), "nightmarefuel", "food")
    assert_equal(Perish("spoiled_food", true), "spoiled_food", "food taken out again")
    for _, other in ipairs({ "soil_amender_fermented", "moonglass", "spoiled_fish", "rottenegg" }) do
        assert_equal(Perish(other), other)
    end
    assert_equal(Perish(nil), nil, "item without a result")
    pouch:PushEvent("itemget", { item = new_entity("rocks") })
end

T["spoken lines come from STRINGS"] = function()
    local source = read_mod("modmain/allegiance.lua")
    assert(not source:find(':Say("', 1, true), "hardcoded line")
    local count = 0
    for key in source:gmatch('"(ANNOUNCE_[%w_]+)"') do
        count = count + 1
        for _, who in ipairs({ "wilson", "willow" }) do
            local speaker = new_entity(who)
            assert_equal(GetString(speaker, key), STRINGS.CHARACTERS.GENERIC[key], who .. " " .. key)
        end
        assert(STRINGS.CHARACTERS.GENERIC[key], "missing line: " .. key)
    end
    assert_equal(count, 6, "number of lines")
end

T["Lunar Pouch doesn't get wet"] = function()
    local pouch = new_pouch("lunar_pouch")
    assert(pouch.components.waterproofer, "waterproofer is missing")
    assert_equal(pouch:HasTag("waterproofer"), true)
end

T["I Will Survive makes the Meat Effigy free"] = function()
    local effigy = new_entity("resurrectionstatue")
    effigy.components.attunable = {
        onattunecostfn = function() return "paid" end,
        SetOnAttuneCostFn = function(s, fn) s.onattunecostfn = fn end,
    }
    apply_hooks(effigy)
    local cost = effigy.components.attunable.onattunecostfn
    assert_equal(cost(effigy, new_wilson()), "paid", "without skill")
    assert_equal(cost(effigy, new_wilson("wilson_survival")), true, "with skill")
end

return T
