-- Gedrag van de serverlogica, met een nagemaakte Wilson.
local T = {}

T["EQUIPSLOTS.BEARD wordt hersteld"] = function() gelijk(EQUIPSLOTS.BEARD, "beard") end

T["Light-Footed geeft alleen snelheid met skill en licht"] = function()
    local w = nieuwe_wilson()
    w.uitrusting.hands = { prefab = "lantern" }
    w:PushEvent("equip")
    gelijk(w.snelheid.wilson_light_speed, nil, "zonder skill")
    zet_skill(w, "wilson_light_speed", true)
    gelijk(w.snelheid.wilson_light_speed, 1.10, "met skill en lantaarn")
    w.uitrusting.hands = { prefab = "axe" }
    w:PushEvent("unequip")
    gelijk(w.snelheid.wilson_light_speed, nil, "zonder licht")
end

T["Efficient Illumination halveert en herstelt de kosten"] = function()
    Recipe2("torch", { Ingredient("cutgrass", 5), Ingredient("twigs", 1) }, TECH.NONE)
    local origineel = AllRecipes.torch.ingredients
    local met, zonder = nieuwe_wilson("wilson_light_crafting"), nieuwe_wilson()
    for _, fn in ipairs({ "DoBuild", "BufferBuild", "HasIngredients" }) do
        local kosten = met.components.builder[fn](met.components.builder, "torch")
        gelijk(kosten[1].amount, 3, fn .. " gras")
        gelijk(kosten[2].amount, 1, fn .. " takjes")
        gelijk(AllRecipes.torch.ingredients, origineel, fn .. " herstelt het recept")
        gelijk(zonder.components.builder[fn](zonder.components.builder, "torch"), origineel, fn .. " zonder skill")
    end
    AllRecipes.torch = nil
end

T["Masterful Refueling geldt alleen voor lichtbronnen"] = function()
    local w = nieuwe_wilson("wilson_light_refuel")
    local bonus = w.components.fuelmaster.bonusfn
    gelijk(bonus(w, {}, { prefab = "lantern" }), 1.5, "lantaarn")
    gelijk(bonus(w, {}, { prefab = "axe" }), 1, "bijl")
    local z = nieuwe_wilson()
    gelijk(z.components.fuelmaster.bonusfn(z, {}, { prefab = "lantern" }), 1, "zonder skill")
end

T["Beast of a Man volgt de baardlengte"] = function()
    local w = nieuwe_wilson("wilson_beard_beast")
    local waarden = w.components.combat.externaldamagetakenmultipliers.waarden
    for _, geval in ipairs({ { 0, nil }, { 1, 0.975 }, { 3, 0.95 }, { 9, 0.925 } }) do
        w.components.beard.bits = geval[1]
        w:PushEvent("wilson_beard_bits_changed")
        gelijk(waarden.wilson_beard_beast, geval[2], geval[1] .. " bits")
    end
    zet_skill(w, "wilson_beard_beast", false)
    gelijk(waarden.wilson_beard_beast, nil, "na verwijderen")
end

T["Clean Shaven geeft 40 sanity extra"] = function()
    local met, zonder = nieuwe_wilson("wilson_beard_shaved"), nieuwe_wilson()
    met:PushEvent("shaved")
    zonder:PushEvent("shaved")
    gelijk(met.components.sanity.delta, 40, "met skill")
    gelijk(zonder.components.sanity.delta, 0, "zonder skill")
end

-- De server (bonussen) en de boom (UI) moeten altijd hetzelfde antwoord geven.
T["Scientist en Survivalist: server en boom zijn het eens"] = function()
    local sci, sur = {}, {}
    for _, id in ipairs(gesorteerd(boom)) do
        if table.contains(boom[id].tags or {}, "scientist") then sci[#sci + 1] = id end
        if table.contains(boom[id].tags or {}, "survivalist") then sur[#sur + 1] = id end
    end
    for _, aff in ipairs({ false, "wilson_allegiance_shadow", "wilson_allegiance_lunar" }) do
        for a = 0, #sci do
            for b = 0, #sur do
                local w = nieuwe_wilson()
                for i = 1, a do w.skills[sci[i]] = true end
                for i = 1, b do w.skills[sur[i]] = true end
                if aff then w.skills[aff] = true end
                w:PushEvent("ms_skilltreeinitialized")

                local diff = a * 1.5 - b
                if aff and diff ~= 0 then diff = diff + (diff > 0 and 1 or -1) end
                local verwacht = diff >= 3 and "scientist" or diff <= -3 and "survivalist" or nil
                local wat = ("%d sci, %d sur, %s"):format(a, b, tostring(aff))
                gelijk(w._wilson_alignment, verwacht, "server " .. wat)
                for _, kant in ipairs({ "scientist", "survivalist" }) do
                    gelijk(boom["wilson_inclination_" .. kant].lock_open("wilson", w.skills), verwacht == kant,
                        "boom " .. kant .. " " .. wat)
                end
                gelijk(w.components.health.maxhealth, verwacht == "survivalist" and 175 or 150, "health " .. wat)
                gelijk(w.components.hunger.max, verwacht == "survivalist" and 175 or 150, "hunger " .. wat)
                gelijk(w.components.sanity.max, verwacht == "survivalist" and 225 or 200, "sanity " .. wat)
            end
        end
    end
end

T["Scientist dupliceert, maar geen transmutaties"] = function()
    local w = nieuwe_wilson("wilson_alchemy_1", "wilson_alchemy_2")
    w:PushEvent("ms_skilltreeinitialized")
    gelijk(w._wilson_alignment, "scientist")
    local echt = math.random
    math.random = function() return 0 end
    SpawnPrefab = function(prefab) return { prefab = prefab } end
    w:PushEvent("builditem", { recipe = { name = "transmute_log" }, item = { prefab = "log" } })
    gelijk(#w.gekregen, 0, "transmutatie")
    w:PushEvent("builditem", { recipe = { name = "axe" }, item = { prefab = "axe" } })
    gelijk(#w.gekregen, 1, "gewoon recept")
    gelijk(w.components.sanity.delta, -10, "sanity")
    math.random = echt
end

T["I Will Survive maakt de Meat Effigy gratis"] = function()
    local effigy = nieuwe_entiteit("resurrectionstatue")
    effigy.components.attunable = {
        onattunecostfn = function() return "betaald" end,
        SetOnAttuneCostFn = function(s, fn) s.onattunecostfn = fn end,
    }
    pas_hooks_toe(effigy)
    local kosten = effigy.components.attunable.onattunecostfn
    gelijk(kosten(effigy, nieuwe_wilson()), "betaald", "zonder skill")
    gelijk(kosten(effigy, nieuwe_wilson("wilson_survival")), true, "met skill")
end

return T
