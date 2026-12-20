-- Skill tree structure, strings, icons and links to recipes.
local T = {}

-- Known problems that still need fixing. Remove the line once that is done.
local KNOWN = {}

T["vanilla validation reports no new FIXME"] = function()
    local seen = {}
    for _, line in ipairs(output) do
        local problem = line:match("FIXME: ([^\n]+)")
        if problem then
            assert(KNOWN[problem], problem)
            seen[problem] = true
        end
    end
    for problem in pairs(KNOWN) do
        assert(seen[problem], "fixed, remove from KNOWN: " .. problem)
    end
end

T["every skill has strings, every lock a description"] = function()
    for id, s in pairs(tree) do
        assert(type(s.desc) == "string" and s.desc ~= "", id .. " has no desc")
        if not s.lock_open or s.infographic then
            assert(type(s.title) == "string" and s.title ~= "", id .. " has no title")
            assert(s.icon or s.button_decorations, id .. " has no icon")
        end
    end
end

T["every skill belongs to a known group"] = function()
    local groups = {}
    for _, o in ipairs(defs.SKILLTREE_ORDERS.wilson) do
        groups[o[1]] = true
        assert(STRINGS.SKILLTREE.PANELS[o[1]:upper()], "missing panel title: " .. o[1])
    end
    for id, s in pairs(tree) do assert(groups[s.group], id .. " has unknown group " .. tostring(s.group)) end
end

T["assets exist and custom icons are declared"] = function()
    local paths = {}
    for _, a in ipairs(modenv.Assets) do
        paths[a.file] = true
        assert(read_mod(a.file), "asset is missing or differs in case: " .. a.file)
    end
    local source = read_mod("scripts/prefabs/skilltree_wilson_rework.lua")
    for icon in source:gmatch('CustomIcon%("([^"]+)"%)') do
        for _, ext in ipairs({ ".tex", ".xml" }) do
            local path = "images/skilltree/" .. icon .. ext
            assert(paths[path], "not in Assets: " .. path)
        end
    end
end

T["recipes point to existing skills and have a description"] = function()
    for name, r in pairs(AllRecipes) do
        local skill = r.builder_skill
        if skill ~= "wilson_alchemy_disabled" then
            assert(not skill or tree[skill], name .. " points to unknown skill " .. tostring(skill))
            local key = (r.description or name):upper()
            assert(STRINGS.RECIPE_DESC[key], "missing RECIPE_DESC: " .. key)
            assert(table.contains(CHARACTER, name), name .. " is not in the crafting menu")
        end
    end
end

T["recipes only use items that exist"] = function()
    for name, r in pairs(AllRecipes) do
        for _, ingredient in ipairs(r.ingredients) do
            -- The game has a name for every item; a wrong prefab gives an empty icon and can't be crafted.
            assert(STRINGS.NAMES[ingredient.type:upper()], name .. " needs unknown item " .. ingredient.type)
        end
    end
end

T["locks open at the right number of skills"] = function()
    local function IsOpen(lock, ...)
        local active = {}
        for _, id in ipairs({ ... }) do active[id] = true end
        return tree[lock].lock_open("wilson", active, false) == true
    end
    assert_equal(IsOpen("wilson_light_lock_2"), false, "light, 0 skills")
    assert_equal(IsOpen("wilson_light_lock_2", "wilson_torch_3"), true, "light, 1 skill")
    assert_equal(IsOpen("wilson_alchemy_6", "wilson_alchemy_1", "wilson_alchemy_2"), false, "boss, 2 skills")
    assert_equal(IsOpen("wilson_alchemy_6", "wilson_alchemy_1", "wilson_alchemy_2", "wilson_alchemy_3"), true, "boss, 3 skills")
    assert_equal(IsOpen("wilson_beard_lock_1", "wilson_beard_3", "wilson_beard_6"), false, "beard, 2 skills")
    assert_equal(IsOpen("wilson_beard_lock_1", "wilson_beard_3", "wilson_beard_6", "wilson_beard_goop"), true, "beard, 3 skills")
end

T["shadow and lunar exclude each other"] = function()
    kv = { fuelweaver_killed = "1", celestialchampion_killed = "1" }
    local shadow, lunar = tree.wilson_allegiance_lock_2.lock_open, tree.wilson_allegiance_lock_3.lock_open
    assert_equal(shadow("wilson", {}), true, "shadow available")
    assert_equal(lunar("wilson", {}), true, "lunar available")
    assert_equal(shadow("wilson", { wilson_allegiance_lunar = true }), false, "shadow after lunar")
    assert_equal(lunar("wilson", { wilson_allegiance_shadow = true }), false, "lunar after shadow")
    kv = {}
    assert_equal(shadow("wilson", {}), false, "shadow without boss kill")
end

return T
