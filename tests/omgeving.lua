-- Nagemaakte spelomgeving: net genoeg van DST om modmain.lua echt uit te voeren.
-- Teksten, craftingfilters en de validatie van de boom komen uit vanilla zelf.
GLOBAL = _G

local function Laad(bron, naam)
    return assert(loadstring(bron, "@" .. naam))
end

-- require: eerst de mod, daarna vanilla, net als in het spel.
table.insert(package.loaders, 2, function(naam)
    local pad = "scripts/" .. naam .. ".lua"
    local bron = lees_mod(pad) or lees_vanilla(pad)
    return bron and Laad(bron, pad) or ("\n\tniet gevonden: " .. pad)
end)

-- Alles wat de mod of vanilla print, zodat tests op "FIXME:" kunnen zoeken.
uitvoer = {}
function print(...)
    local t = {}
    for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
    uitvoer[#uitvoer + 1] = table.concat(t, "\t")
end

-- Hulpfuncties van het spel -------------------------------------------------------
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
function gesorteerd(t)
    local s = {}
    for k in pairs(t) do s[#s + 1] = k end
    table.sort(s, function(a, b) return tostring(a) < tostring(b) end)
    return s
end
function orderedPairs(t)
    local s, i = gesorteerd(t), 0
    return function()
        i = i + 1
        if s[i] ~= nil then return s[i], t[s[i]] end
    end
end
function Vector3(x, y, z) return { x = x, y = y, z = z } end

-- Globals van het spel -------------------------------------------------------------
RADIANS      = 180 / math.pi
TWOPI        = 2 * math.pi
TECH         = { NONE = "NONE" }
FUELTYPE     = { NIGHTMARE = "NIGHTMARE" }
EQUIPSLOTS   = { HANDS = "hands", HEAD = "head", BODY = "body" } -- BEARD ontbreekt bewust
TUNING       = { SKILLS = { WILSON_TORCH_6 = 5 }, WILSON_BEARD_BITS = { LEVEL1 = 1, LEVEL2 = 3, LEVEL3 = 9 } }
TheWorld     = { ismastersim = true, state = {} }
TheNet       = { IsDedicated = function() return false end }
kv           = {}
TheGenericKV = { GetKV = function(_, k) return kv[k] end }

-- Echte vanilla-teksten.
Laad(lees_vanilla("scripts/strings.lua"), "strings.lua")()

package.preload["containers"] = function()
    return { params = { piggyback = { issidewidget = true, type = "pack", openlimit = 1,
        widget = { animbank = "bank", animbuild = "build", pos = Vector3(-5, -50, 0) } } } }
end

-- De bomen van andere personages horen niet bij deze mod.
for naam in lees_vanilla("scripts/prefabs/skilltree_defs.lua"):gmatch('\n    "([%w_]+)",') do
    package.preload["prefabs/skilltree_" .. naam] = function() return function() end end
end

-- Recepten --------------------------------------------------------------------------
function Ingredient(type, amount) return { type = type, amount = amount } end
AllRecipes = {}
function Recipe2(naam, ingredienten, tech, config)
    local r = { name = naam, ingredients = ingredienten, tech = tech }
    for k, v in pairs(config or {}) do r[k] = v end
    AllRecipes[naam] = r
end
local recepten = {}
for regel in lees_vanilla("scripts/recipes.lua"):gmatch("[^\r\n]+") do
    if regel:find('^Recipe2%("transmute_') then recepten[#recepten + 1] = regel end
end
assert(#recepten > 20, "vanilla-recepten niet gevonden")
Laad(table.concat(recepten, "\n"), "recipes.lua")()

local blok = lees_vanilla("scripts/recipes_filter.lua"):match("CRAFTING_FILTERS%.CHARACTER%.recipes%s*=%s*(%b{})")
assert(blok, "CHARACTER-filter niet gevonden in recipes_filter.lua")
CHARACTER = Laad("return " .. blok, "recipes_filter.lua")()

-- Omgeving van de mod ----------------------------------------------------------------
hooks = { prefab = {}, component = {}, class = {} }
local function Hook(soort)
    return function(naam, fn)
        hooks[soort][naam] = hooks[soort][naam] or {}
        table.insert(hooks[soort][naam], fn)
    end
end

achtergrond = {}
local env = {
    GLOBAL = _G, TUNING = TUNING, MODROOT = "", modname = "test",
    pairs = pairs, ipairs = ipairs, print = print, math = math, table = table, type = type,
    string = string, tostring = tostring, require = require,
    Asset = function(soort, pad) return { type = soort, file = pad } end,
    AddPrefabPostInit = Hook("prefab"),
    AddComponentPostInit = Hook("component"),
    AddClassPostConstruct = Hook("class"),
    RegisterSkilltreeBGForCharacter = function(atlas, char) achtergrond[char] = atlas end,
    AddRecipe2 = function(naam, ingredienten, tech, config, filters)
        Recipe2(naam, ingredienten, tech, config)
        for _, f in ipairs(filters or {}) do
            assert(f == "CHARACTER", "onverwacht filter: " .. f)
            -- Net als vanilla: een naam die er al in staat, houdt zijn plek.
            if not table.contains(CHARACTER, naam) then table.insert(CHARACTER, naam) end
        end
    end,
    RemoveRecipeFromFilter = function(naam, f)
        assert(f == "CHARACTER")
        table.removearrayvalue(CHARACTER, naam)
    end,
}
env.env = env
env.modimport = function(naam)
    local pad = naam:find("%.lua$") and naam or (naam .. ".lua")
    local bron = assert(lees_mod(pad), "modimport niet gevonden: " .. pad)
    setfenv(Laad(bron, pad), env)()
end
modenv = env

-- Platte kopie van een tabel met alleen eenvoudige waarden, om verschillen te vinden.
local function Plat(t, pad, uit)
    for k, v in pairs(t) do
        local p = pad .. "." .. tostring(k)
        if type(v) == "table" then Plat(v, p, uit) else uit[p] = tostring(v) end
    end
    return uit
end
local teksten_voor, tuning_voor = Plat(STRINGS, "STRINGS", {}), Plat(TUNING, "TUNING", {})

env.modimport("modmain.lua")

defs = require("prefabs/skilltree_defs")
boom = defs.SKILLTREE_DEFS.wilson

function momentopname()
    local r = {}
    local function Zet(...) r[#r + 1] = table.concat({ ... }, " ") end
    local function Verschil(voor, na)
        for _, k in ipairs(gesorteerd(na)) do
            if voor[k] ~= na[k] then Zet(k, "=", (na[k]:gsub("\n", "\\n"))) end
        end
    end
    Zet("# Assets")
    for _, a in ipairs(env.Assets) do Zet(a.type, a.file) end
    for _, p in ipairs(env.PrefabFiles) do Zet("PREFAB", p) end
    Zet("BG", achtergrond.wilson)
    Zet("# Craftingvolgorde")
    for _, n in ipairs(CHARACTER) do
        if n:find("transmute_") or n:find("_pouch") then Zet(n) end
    end
    Zet("# Recepten")
    for _, n in ipairs(gesorteerd(AllRecipes)) do
        local ing, conf = {}, {}
        for _, i in ipairs(AllRecipes[n].ingredients) do ing[#ing + 1] = i.amount .. "x" .. i.type end
        for _, k in ipairs(gesorteerd(AllRecipes[n])) do
            if k ~= "ingredients" and k ~= "name" then conf[#conf + 1] = k .. "=" .. tostring(AllRecipes[n][k]) end
        end
        Zet(n, "<-", table.concat(ing, "+"), "|", table.concat(conf, " "))
    end
    Zet("# Hooks")
    for _, soort in ipairs(gesorteerd(hooks)) do
        for _, n in ipairs(gesorteerd(hooks[soort])) do Zet(soort, n, #hooks[soort][n] .. "x") end
    end
    Zet("# Containers")
    for _, c in ipairs({ "shadow_pouch", "lunar_pouch" }) do
        local p = Plat(require("containers").params[c], c, {})
        for _, k in ipairs(gesorteerd(p)) do Zet(k, "=", p[k]) end
    end
    Zet("# Tuning")
    Verschil(tuning_voor, Plat(TUNING, "TUNING", {}))
    Zet("# Teksten")
    Verschil(teksten_voor, Plat(STRINGS, "STRINGS", {}))
    Zet("# Boom")
    for _, id in ipairs(gesorteerd(boom)) do
        local p = Plat(boom[id], id, {})
        for _, k in ipairs(gesorteerd(p)) do
            if not p[k]:find("^function") and not k:find("%.title$") and not k:find("%.desc$") then
                Zet(k, "=", p[k])
            end
        end
    end
    return table.concat(r, "\n") .. "\n"
end

-- Nagemaakte entiteiten --------------------------------------------------------------
local function Modifiers()
    local m = { waarden = {} }
    function m:SetModifier(_, v, key) self.waarden[key] = v end
    function m:RemoveModifier(_, key) self.waarden[key] = nil end
    return m
end

function nieuwe_entiteit(prefab)
    local inst = { prefab = prefab, components = {}, tags = {}, luisteraars = {}, taken = {} }
    function inst:ListenForEvent(ev, fn, bron)
        local l = (bron or self).luisteraars
        l[ev] = l[ev] or {}
        table.insert(l[ev], fn)
    end
    function inst:RemoveEventCallback(ev, fn, bron)
        table.removearrayvalue((bron or self).luisteraars[ev] or {}, fn)
    end
    function inst:PushEvent(ev, data)
        local kopie = {}
        for i, fn in ipairs(self.luisteraars[ev] or {}) do kopie[i] = fn end
        for _, fn in ipairs(kopie) do fn(self, data) end
    end
    function inst:DoTaskInTime(_, fn) table.insert(self.taken, fn) end
    function inst:VoerTakenUit()
        while #self.taken > 0 do table.remove(self.taken, 1)(self) end
    end
    function inst:AddTag(t) self.tags[t] = true end
    function inst:RemoveTag(t) self.tags[t] = nil end
    function inst:HasTag(t) return self.tags[t] == true end
    function inst:IsValid() return true end
    function inst:AddComponent(n)
        assert(n == "fuelmaster", "component niet nagemaakt: " .. n)
        self.components[n] = { SetBonusFn = function(s, fn) s.bonusfn = fn end }
    end
    return inst
end

function pas_hooks_toe(inst)
    for _, fn in ipairs(hooks.prefab[inst.prefab] or {}) do fn(inst) end
    inst:VoerTakenUit()
    return inst
end

-- Een Wilson met de opgegeven actieve skills.
function nieuwe_wilson(...)
    local w = nieuwe_entiteit("wilson")
    w.skills, w.uitrusting, w.gekregen, w.snelheid = {}, {}, {}, {}
    local c = w.components
    c.skilltreeupdater = {
        IsActivated = function(_, id) return w.skills[id] == true end,
        CountSkillTag = function(_, tag) return defs.FN.CountTags("wilson", tag, w.skills) end,
    }
    c.inventory = {
        GetEquippedItem = function(_, slot) return w.uitrusting[slot] end,
        GiveItem = function(_, item) table.insert(w.gekregen, item) end,
    }
    c.locomotor = {
        SetExternalSpeedMultiplier = function(_, _, key, v) w.snelheid[key] = v end,
        RemoveExternalSpeedMultiplier = function(_, _, key) w.snelheid[key] = nil end,
    }
    c.combat = { externaldamagetakenmultipliers = Modifiers() }
    c.health = { maxhealth = 150, SetMaxHealth = function(s, v) s.maxhealth = v end }
    c.hunger = { max = 150 }
    c.sanity = { max = 200, delta = 0, DoDelta = function(s, v) s.delta = s.delta + v end }
    c.beard = { bits = 0 }
    local function Kosten(_, naam)
        return AllRecipes[type(naam) == "table" and naam.name or naam].ingredients
    end
    c.builder = { DoBuild = Kosten, BufferBuild = Kosten, HasIngredients = Kosten }
    for _, id in ipairs({ ... }) do w.skills[id] = true end
    return pas_hooks_toe(w)
end

function zet_skill(w, id, aan)
    w.skills[id] = aan or nil
    local s = boom[id]
    local fn = aan and s.onactivate or not aan and s.ondeactivate
    if fn then fn(w, false) end
    w:PushEvent(aan and "onactivateskill_server" or "ondeactivateskill_server", { skill = id })
    w:VoerTakenUit()
end

function gelijk(echt, verwacht, wat)
    if echt ~= verwacht then
        error(("%s: verwacht %s, kreeg %s"):format(wat or "waarde", tostring(verwacht), tostring(echt)), 2)
    end
end
