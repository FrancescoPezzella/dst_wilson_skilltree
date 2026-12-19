-- Scientist/Survivalist calculation. Shared by the server (bonuses) and the
-- skill tree (UI) so both always agree.
local Inclination = {}

local SCIENTIST_WEIGHT = 1.5 -- there are fewer Scientist skills, so each one weighs more

-- IsActive(id) returns whether a skill is active.
function Inclination.GetAffinity(IsActive)
    return IsActive("wilson_allegiance_shadow") and "shadow"
        or IsActive("wilson_allegiance_lunar") and "lunar"
        or nil
end

-- Positive = leaning Scientist, negative = leaning Survivalist.
-- An affinity pushes the balance one extra point in the direction it already leans.
function Inclination.GetDiff(num_scientist, num_survivalist, affinity)
    local diff = num_scientist * SCIENTIST_WEIGHT - num_survivalist
    if affinity then
        if diff < 0 then diff = diff - 1
        elseif diff > 0 then diff = diff + 1 end
    end
    return diff
end

function Inclination.GetResult(diff)
    if math.abs(diff) >= TUNING.SKILLS.WILSON.INCLINATION_THRESHOLD then
        return diff > 0 and "scientist" or "survivalist"
    end
    return nil
end

return Inclination
