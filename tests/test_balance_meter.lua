-- The balance meter in the UI, with fake widgets: how many tokens are lit?
local T = {}

local function NewWidget()
    local w = {}
    local anim = setmetatable({ IsCurrentAnimation = function(_, a) return w.anim == a end,
        PlayAnimation = function(_, a) w.anim = a end, PushAnimation = function(_, a) w.anim = a end },
        { __index = function() return function() end end })
    function w:GetAnimState() return anim end
    function w:AddChild(child) return child end
    return setmetatable(w, { __index = function(_, k)
        if k:find("^[A-Z]") then return function() end end -- unknown widget methods do nothing
    end })
end
package.preload["widgets/uianim"] = function() return NewWidget end
package.preload["widgets/widget"] = function() return NewWidget end

local function GetState(button)
    local function Row(tokens)
        local r = {}
        for i, t in ipairs(tokens) do r[i] = t.tokenstate end
        return table.concat(r, ",")
    end
    return Row(button.tokens_sci) .. " | " .. Row(button.tokens_sur)
end

local CASES = {
    { "empty", {}, "off,off,off | off,off,off" },
    { "2 scientist", { "wilson_alchemy_1", "wilson_alchemy_2" }, "on,on,on | off,off,off" },
    { "3 scientist", { "wilson_alchemy_1", "wilson_alchemy_2", "wilson_alchemy_3" }, "on,on,overcharged | off,off,off" },
    { "2 survivalist", { "wilson_torch_3", "wilson_torch_7" }, "off,off,off | on,on,off" },
    { "2 survivalist + shadow", { "wilson_torch_3", "wilson_torch_7", "wilson_allegiance_shadow" },
        "shadow,off,off | shadow,on,on" },
    { "only lunar", { "wilson_allegiance_lunar" }, "lunar,off,off | lunar,off,off" },
}

T["tokens are correct on open and after a change"] = function()
    local meter = tree.wilson_inclination_meter.button_decorations
    local persistent = NewWidget()
    meter.init(persistent, nil, false, "wilson", {})
    for _, case in ipairs(CASES) do
        local active = {}
        for _, id in ipairs(case[2]) do active[id] = true end
        local button = NewWidget()
        meter.init(button, nil, false, "wilson", active)
        assert_equal(GetState(button), case[3], case[1] .. " (open)")
        meter.onskillschanged(persistent, nil, false, "wilson", active)
        assert_equal(GetState(persistent), case[3], case[1] .. " (change)")
    end
    meter.onskillschanged(persistent, nil, false, "wilson", nil)
    assert_equal(GetState(persistent), CASES[1][3], "without skill data")
end

return T
