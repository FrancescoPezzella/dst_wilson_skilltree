-- Berekening van Scientist/Survivalist. Gedeeld door de server (bonussen) en de
-- skill tree (UI), zodat beide altijd hetzelfde antwoord geven.
local Inclination = {}

local SCIENTIST_WEIGHT = 1.5 -- er zijn minder Scientist-skills, dus ze tellen zwaarder

-- IsActive(id) geeft terug of een skill actief is.
function Inclination.GetAffinity(IsActive)
    return IsActive("wilson_allegiance_shadow") and "shadow"
        or IsActive("wilson_allegiance_lunar") and "lunar"
        or nil
end

-- Positief = richting Scientist, negatief = richting Survivalist.
-- Een affiniteit duwt de balans één punt verder in de richting waar hij al heen helt.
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
