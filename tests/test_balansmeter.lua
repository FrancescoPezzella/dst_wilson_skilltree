-- De balansmeter in de UI, met nagemaakte widgets: hoeveel tokens branden er?
local T = {}

local function NieuweWidget()
    local w = {}
    local anim = setmetatable({ IsCurrentAnimation = function(_, a) return w.anim == a end,
        PlayAnimation = function(_, a) w.anim = a end, PushAnimation = function(_, a) w.anim = a end },
        { __index = function() return function() end end })
    function w:GetAnimState() return anim end
    function w:AddChild(kind) return kind end
    return setmetatable(w, { __index = function(_, k)
        if k:find("^[A-Z]") then return function() end end -- onbekende widgetmethodes doen niets
    end })
end
package.preload["widgets/uianim"] = function() return NieuweWidget end
package.preload["widgets/widget"] = function() return NieuweWidget end

local function Staat(knop)
    local function Rij(tokens)
        local r = {}
        for i, t in ipairs(tokens) do r[i] = t.tokenstate end
        return table.concat(r, ",")
    end
    return Rij(knop.tokens_sci) .. " | " .. Rij(knop.tokens_sur)
end

local GEVALLEN = {
    { "leeg", {}, "off,off,off | off,off,off" },
    { "2 scientist", { "wilson_alchemy_1", "wilson_alchemy_2" }, "on,on,on | off,off,off" },
    { "3 scientist", { "wilson_alchemy_1", "wilson_alchemy_2", "wilson_alchemy_3" }, "on,on,overcharged | off,off,off" },
    { "2 survivalist", { "wilson_torch_3", "wilson_torch_7" }, "off,off,off | on,on,off" },
    { "2 survivalist + shadow", { "wilson_torch_3", "wilson_torch_7", "wilson_allegiance_shadow" },
        "shadow,off,off | shadow,on,on" },
    { "alleen lunar", { "wilson_allegiance_lunar" }, "lunar,off,off | lunar,off,off" },
}

T["tokens kloppen bij openen en na een wijziging"] = function()
    local meter = boom.wilson_inclination_meter.button_decorations
    local blijvend = NieuweWidget()
    meter.init(blijvend, nil, false, "wilson", {})
    for _, geval in ipairs(GEVALLEN) do
        local actief = {}
        for _, id in ipairs(geval[2]) do actief[id] = true end
        local knop = NieuweWidget()
        meter.init(knop, nil, false, "wilson", actief)
        gelijk(Staat(knop), geval[3], geval[1] .. " (openen)")
        meter.onskillschanged(blijvend, nil, false, "wilson", actief)
        gelijk(Staat(blijvend), geval[3], geval[1] .. " (wijziging)")
    end
    meter.onskillschanged(blijvend, nil, false, "wilson", nil)
    gelijk(Staat(blijvend), GEVALLEN[1][3], "zonder skilldata")
end

return T
