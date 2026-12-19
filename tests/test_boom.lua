-- Structuur van de skill tree, teksten, iconen en koppelingen met recepten.
local T = {}

-- Bekende fouten die nog opgelost moeten worden. Haal de regel weg zodra dat is gebeurd.
local BEKEND = {
    ["Skill Tree for wilson has TOO MANY defaultfocus skills! This will be bad for controllers."] = true,
}

T["vanilla-validatie geeft geen nieuwe FIXME"] = function()
    local gezien = {}
    for _, regel in ipairs(uitvoer) do
        local fout = regel:match("FIXME: ([^\n]+)")
        if fout then
            assert(BEKEND[fout], fout)
            gezien[fout] = true
        end
    end
    for fout in pairs(BEKEND) do
        assert(gezien[fout], "opgelost, haal uit BEKEND: " .. fout)
    end
end

T["elke skill heeft teksten, elke lock een uitleg"] = function()
    for id, s in pairs(boom) do
        assert(type(s.desc) == "string" and s.desc ~= "", id .. " mist desc")
        if not s.lock_open or s.infographic then
            assert(type(s.title) == "string" and s.title ~= "", id .. " mist title")
            assert(s.icon or s.button_decorations, id .. " mist een icoon")
        end
    end
end

T["elke skill zit in een bekende groep"] = function()
    local groepen = {}
    for _, o in ipairs(defs.SKILLTREE_ORDERS.wilson) do
        groepen[o[1]] = true
        assert(STRINGS.SKILLTREE.PANELS[o[1]:upper()], "paneltitel ontbreekt: " .. o[1])
    end
    for id, s in pairs(boom) do assert(groepen[s.group], id .. " heeft onbekende groep " .. tostring(s.group)) end
end

T["assets bestaan en eigen iconen zijn gedeclareerd"] = function()
    local paden = {}
    for _, a in ipairs(modenv.Assets) do
        paden[a.file] = true
        assert(lees_mod(a.file), "asset ontbreekt of wijkt af in hoofdletters: " .. a.file)
    end
    local bron = lees_mod("scripts/prefabs/skilltree_wilson_rework.lua")
    for icoon in bron:gmatch('CustomIcon%("([^"]+)"%)') do
        for _, ext in ipairs({ ".tex", ".xml" }) do
            local pad = "images/skilltree/" .. icoon .. ext
            assert(paden[pad], "niet in Assets: " .. pad)
        end
    end
end

T["recepten verwijzen naar bestaande skills en hebben een beschrijving"] = function()
    for naam, r in pairs(AllRecipes) do
        local skill = r.builder_skill
        if skill ~= "wilson_alchemy_disabled" then
            assert(not skill or boom[skill], naam .. " verwijst naar onbekende skill " .. tostring(skill))
            local sleutel = (r.description or naam):upper()
            assert(STRINGS.RECIPE_DESC[sleutel], "RECIPE_DESC ontbreekt: " .. sleutel)
            assert(table.contains(CHARACTER, naam), naam .. " staat niet in het craftingmenu")
        end
    end
end

T["locks gaan open bij het juiste aantal skills"] = function()
    local function Open(lock, ...)
        local actief = {}
        for _, id in ipairs({ ... }) do actief[id] = true end
        return boom[lock].lock_open("wilson", actief, false) == true
    end
    gelijk(Open("wilson_light_lock_2"), false, "licht, 0 skills")
    gelijk(Open("wilson_light_lock_2", "wilson_torch_3"), true, "licht, 1 skill")
    gelijk(Open("wilson_alchemy_6", "wilson_alchemy_1", "wilson_alchemy_2"), false, "boss, 2 skills")
    gelijk(Open("wilson_alchemy_6", "wilson_alchemy_1", "wilson_alchemy_2", "wilson_alchemy_3"), true, "boss, 3 skills")
    gelijk(Open("wilson_beard_lock_1", "wilson_beard_3", "wilson_beard_6"), false, "baard, 2 skills")
    gelijk(Open("wilson_beard_lock_1", "wilson_beard_3", "wilson_beard_6", "wilson_beard_goop"), true, "baard, 3 skills")
end

T["shadow en lunar sluiten elkaar uit"] = function()
    kv = { fuelweaver_killed = "1", celestialchampion_killed = "1" }
    local shadow, lunar = boom.wilson_allegiance_lock_2.lock_open, boom.wilson_allegiance_lock_3.lock_open
    gelijk(shadow("wilson", {}), true, "shadow vrij")
    gelijk(lunar("wilson", {}), true, "lunar vrij")
    gelijk(shadow("wilson", { wilson_allegiance_lunar = true }), false, "shadow na lunar")
    gelijk(lunar("wilson", { wilson_allegiance_shadow = true }), false, "lunar na shadow")
    kv = {}
    gelijk(shadow("wilson", {}), false, "shadow zonder baas")
end

return T
