-- Fake game environment: just enough of DST to really run modmain.lua.
-- Strings, crafting filters and the tree validation come from vanilla itself.
GLOBAL = _G

local function Load(source, name)
    return assert(loadstring(source, "@" .. name))
end

-- require: the mod first, then vanilla, just like in the game.
table.insert(package.loaders, 2, function(name)
    local path = "scripts/" .. name .. ".lua"
    local source = read_mod(path) or read_vanilla(path)
    return source and Load(source, path) or ("\n\tnot found: " .. path)
end)

-- Everything the mod or vanilla prints, so tests can look for "FIXME:".
output = {}
function print(...)
    local t = {}
    for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
    output[#output + 1] = table.concat(t, "\t")
end

-- Game helper functions -------------------------------------------------------------
function table.contains(t, v)
    for _, x in pairs(t) do if x == v then return true end end
    return false
end
function table.invert(t)
    local r = {}
    for k, v in pairs(t) do r[v] = k end
    return r
end
function table.removearrayvalue(t, v)
    for i, x in ipairs(t) do if x == v then return table.remove(t, i) end end
end
function GetTableSize(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end
function sorted_keys(t)
    local s = {}
    for k in pairs(t) do s[#s + 1] = k end
    table.sort(s, function(a, b) return tostring(a) < tostring(b) end)
    return s
end
function orderedPairs(t)
    local s, i = sorted_keys(t), 0
    return function()
        i = i + 1
        if s[i] ~= nil then return s[i], t[s[i]] end
    end
end
function Vector3(x, y, z) return { x = x, y = y, z = z } end

-- Game globals ----------------------------------------------------------------------
RADIANS      = 180 / math.pi
TWOPI        = 2 * math.pi
TECH         = { NONE = "NONE" }
FUELTYPE     = { NIGHTMARE = "NIGHTMARE" }
EQUIPSLOTS   = { HANDS = "hands", HEAD = "head", BODY = "body" } -- BEARD is missing on purpose
TUNING       = { SKILLS = { WILSON_TORCH_6 = 5 }, WILSON_BEARD_BITS = { LEVEL1 = 1, LEVEL2 = 3, LEVEL3 = 9 } }
TheWorld     = { ismastersim = true, state = {} }
TheNet       = { IsDedicated = function() return false end }
kv           = {}
TheGenericKV = { GetKV = function(_, k) return kv[k] end }

-- Real vanilla strings.
Load(read_vanilla("scripts/strings.lua"), "strings.lua")()
Load(read_vanilla("scripts/stringutil.lua"), "stringutil.lua")() -- GetString

package.preload["containers"] = function()
    return { params = { piggyback = { issidewidget = true, type = "pack", openlimit = 1,
        widget = { animbank = "bank", animbuild = "build", pos = Vector3(-5, -50, 0) } } } }
end

-- Other characters' trees are not part of this mod.
for name in read_vanilla("scripts/prefabs/skilltree_defs.lua"):gmatch('\n    "([%w_]+)",') do
    package.preload["prefabs/skilltree_" .. name] = function() return function() end end
end

-- Recipes ---------------------------------------------------------------------------
function Ingredient(type, amount) return { type = type, amount = amount } end
AllRecipes = {}
function Recipe2(name, ingredients, tech, config)
    local r = { name = name, ingredients = ingredients, tech = tech }
    for k, v in pairs(config or {}) do r[k] = v end
    AllRecipes[name] = r
end
local recipes = {}
for line in read_vanilla("scripts/recipes.lua"):gmatch("[^\r\n]+") do
    if line:find('^Recipe2%("transmute_') then recipes[#recipes + 1] = line end
end
assert(#recipes > 20, "vanilla recipes not found")
Load(table.concat(recipes, "\n"), "recipes.lua")()

local block = read_vanilla("scripts/recipes_filter.lua"):match("CRAFTING_FILTERS%.CHARACTER%.recipes%s*=%s*(%b{})")
assert(block, "CHARACTER filter not found in recipes_filter.lua")
CHARACTER = Load("return " .. block, "recipes_filter.lua")()

-- Mod environment -------------------------------------------------------------------
hooks = { prefab = {}, component = {}, class = {} }
local function Hook(kind)
    return function(name, fn)
        hooks[kind][name] = hooks[kind][name] or {}
        table.insert(hooks[kind][name], fn)
    end
end

backgrounds = {}
local env = {
    GLOBAL = _G, TUNING = TUNING, MODROOT = "", modname = "test",
    pairs = pairs, ipairs = ipairs, print = print, math = math, table = table, type = type,
    string = string, tostring = tostring, require = require,
    Asset = function(kind, path) return { type = kind, file = path } end,
    AddPrefabPostInit = Hook("prefab"),
    AddPlayerPostInit = function(fn) Hook("prefab")("(any player)", fn) end,
    AddComponentPostInit = Hook("component"),
    AddClassPostConstruct = Hook("class"),
    RegisterSkilltreeBGForCharacter = function(atlas, char) backgrounds[char] = atlas end,
    AddRecipe2 = function(name, ingredients, tech, config, filters)
        Recipe2(name, ingredients, tech, config)
        for _, f in ipairs(filters or {}) do
            assert(f == "CHARACTER", "unexpected filter: " .. f)
            -- Same as vanilla: a name that is already listed keeps its position.
            if not table.contains(CHARACTER, name) then table.insert(CHARACTER, name) end
        end
    end,
    RemoveRecipeFromFilter = function(name, f)
        assert(f == "CHARACTER")
        table.removearrayvalue(CHARACTER, name)
    end,
}
env.env = env
env.modimport = function(name)
    local path = name:find("%.lua$") and name or (name .. ".lua")
    local source = assert(read_mod(path), "modimport not found: " .. path)
    setfenv(Load(source, path), env)()
end
modenv = env

-- Flat copy of a table holding only plain values, used to find differences.
local function Flatten(t, path, out)
    for k, v in pairs(t) do
        local p = path .. "." .. tostring(k)
        if type(v) == "table" then Flatten(v, p, out) else out[p] = tostring(v) end
    end
    return out
end
local strings_before, tuning_before = Flatten(STRINGS, "STRINGS", {}), Flatten(TUNING, "TUNING", {})

env.modimport("modmain.lua")

defs = require("prefabs/skilltree_defs")
tree = defs.SKILLTREE_DEFS.wilson

function snapshot()
    local r = {}
    local function Add(...) r[#r + 1] = table.concat({ ... }, " ") end
    local function AddChanges(before, after)
        for _, k in ipairs(sorted_keys(after)) do
            if before[k] ~= after[k] then Add(k, "=", (after[k]:gsub("\n", "\\n"))) end
        end
    end
    Add("# Assets")
    for _, a in ipairs(env.Assets) do Add(a.type, a.file) end
    for _, p in ipairs(env.PrefabFiles) do Add("PREFAB", p) end
    Add("BG", backgrounds.wilson)
    Add("# Crafting order")
    for _, n in ipairs(CHARACTER) do
        if n:find("transmute_") or n:find("_pouch") then Add(n) end
    end
    Add("# Recipes")
    for _, n in ipairs(sorted_keys(AllRecipes)) do
        local ingredients, config = {}, {}
        for _, i in ipairs(AllRecipes[n].ingredients) do
            ingredients[#ingredients + 1] = i.amount .. "x" .. i.type
        end
        for _, k in ipairs(sorted_keys(AllRecipes[n])) do
            if k ~= "ingredients" and k ~= "name" then
                config[#config + 1] = k .. "=" .. tostring(AllRecipes[n][k])
            end
        end
        Add(n, "<-", table.concat(ingredients, "+"), "|", table.concat(config, " "))
    end
    Add("# Hooks")
    for _, kind in ipairs(sorted_keys(hooks)) do
        for _, n in ipairs(sorted_keys(hooks[kind])) do Add(kind, n, #hooks[kind][n] .. "x") end
    end
    Add("# Containers")
    for _, c in ipairs({ "shadow_pouch", "lunar_pouch" }) do
        local p = Flatten(require("containers").params[c], c, {})
        for _, k in ipairs(sorted_keys(p)) do Add(k, "=", p[k]) end
    end
    Add("# Tuning")
    AddChanges(tuning_before, Flatten(TUNING, "TUNING", {}))
    Add("# Strings")
    AddChanges(strings_before, Flatten(STRINGS, "STRINGS", {}))
    Add("# Tree")
    for _, id in ipairs(sorted_keys(tree)) do
        local p = Flatten(tree[id], id, {})
        for _, k in ipairs(sorted_keys(p)) do
            if not p[k]:find("^function") and not k:find("%.title$") and not k:find("%.desc$") then
                Add(k, "=", p[k])
            end
        end
    end
    return table.concat(r, "\n") .. "\n"
end

-- Fake entities ---------------------------------------------------------------------
function Modifiers()
    local m = { values = {} }
    function m:SetModifier(_, v, key) self.values[key] = v end
    function m:RemoveModifier(_, key) self.values[key] = nil end
    return m
end

function new_entity(prefab)
    local inst = { prefab = prefab, components = {}, tags = {}, listeners = {}, tasks = {} }
    function inst:ListenForEvent(event, fn, source)
        local l = (source or self).listeners
        l[event] = l[event] or {}
        table.insert(l[event], fn)
    end
    function inst:RemoveEventCallback(event, fn, source)
        table.removearrayvalue((source or self).listeners[event] or {}, fn)
    end
    function inst:PushEvent(event, data)
        local copy = {}
        for i, fn in ipairs(self.listeners[event] or {}) do copy[i] = fn end
        for _, fn in ipairs(copy) do fn(self, data) end
    end
    function inst:DoTaskInTime(_, fn) table.insert(self.tasks, fn) end
    function inst:RunTasks()
        while #self.tasks > 0 do table.remove(self.tasks, 1)(self) end
    end
    function inst:AddTag(t) self.tags[t] = true end
    function inst:RemoveTag(t) self.tags[t] = nil end
    function inst:HasTag(t) return self.tags[t] == true end
    function inst:IsValid() return true end
    function inst:AddComponent(n)
        local fakes = {
            fuelmaster = { SetBonusFn = function(s, fn) s.bonusfn = fn end },
            fueled = {},
            rechargeable = {
                charged = true,
                IsCharged = function(s) return s.charged end,
                Discharge = function(s) s.charged = false end,
            },
        }
        self.components[n] = assert(fakes[n], "component not faked: " .. n)
    end
    return inst
end

function apply_hooks(inst)
    for _, fn in ipairs(hooks.prefab[inst.prefab] or {}) do fn(inst) end
    if inst.prefab == "wilson" then
        for _, fn in ipairs(hooks.prefab["(any player)"] or {}) do fn(inst) end
    end
    inst:RunTasks()
    return inst
end

-- Runs the real pouch prefab with just enough engine around it.
function new_pouch(name)
    local function Anything()
        return setmetatable({}, { __index = function() return function() end end })
    end
    Asset = function() end
    MakeInventoryPhysics = function() end
    Prefab = function(_, fn) return fn end
    CreateEntity = function()
        local inst = new_entity(name)
        inst.entity, inst.AnimState = Anything(), Anything()
        function inst:AddComponent(n) self.components[n] = Anything() end
        return inst
    end
    return require("prefabs/" .. name)()
end

-- A Wilson with the given skills active.
function new_wilson(...)
    local w = new_entity("wilson")
    w.skills, w.equipment, w.received, w.speed = {}, {}, {}, {}
    local c = w.components
    c.skilltreeupdater = {
        IsActivated = function(_, id) return w.skills[id] == true end,
        CountSkillTag = function(_, tag) return defs.FN.CountTags("wilson", tag, w.skills) end,
    }
    c.inventory = {
        GetEquippedItem = function(_, slot) return w.equipment[slot] end,
        GiveItem = function(_, item) table.insert(w.received, item) end,
        FindItems = function(_, fn)
            local found = {}
            for _, item in ipairs(w.received) do if fn(item) then table.insert(found, item) end end
            return found
        end,
        FindItem = function(s, fn) return s:FindItems(fn)[1] end,
        EquipHasTag = function(_, tag)
            for _, item in pairs(w.equipment) do if item.HasTag and item:HasTag(tag) then return true end end
        end,
    }
    c.locomotor = {
        SetExternalSpeedMultiplier = function(_, _, key, v) w.speed[key] = v end,
        RemoveExternalSpeedMultiplier = function(_, _, key) w.speed[key] = nil end,
    }
    c.combat = { externaldamagetakenmultipliers = Modifiers() }
    c.health = {
        maxhealth = 150, currenthealth = 150,
        SetMaxHealth = function(s, v) s.maxhealth, s.currenthealth = v, v end,
        GetMaxWithPenalty = function(s) return s.maxhealth end,
        ForceUpdateHUD = function() end,
    }
    c.hunger = { max = 150, current = 150, SetCurrent = function(s, v) s.current = math.max(0, math.min(v, s.max)) end }
    c.sanity = { max = 200, current = 200, delta = 0, DoDelta = function(s, v)
        s.delta, s.current = s.delta + v, math.max(0, math.min(s.current + v, s.max))
    end }
    c.beard = { bits = 0 }
    local function GetCost(_, recipe)
        return AllRecipes[type(recipe) == "table" and recipe.name or recipe].ingredients
    end
    c.builder = { DoBuild = GetCost, BufferBuild = GetCost, HasIngredients = GetCost }
    for _, id in ipairs({ ... }) do w.skills[id] = true end
    return apply_hooks(w)
end

function set_skill(w, id, on)
    w.skills[id] = on or nil
    local s = tree[id]
    local fn = on and s.onactivate or not on and s.ondeactivate
    if fn then fn(w, false) end
    w:PushEvent(on and "onactivateskill_server" or "ondeactivateskill_server", { skill = id })
    w:RunTasks()
end

function assert_equal(actual, expected, what)
    if actual ~= expected then
        error(("%s: expected %s, got %s"):format(what or "value", tostring(expected), tostring(actual)), 2)
    end
end
