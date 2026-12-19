local STRINGS    = GLOBAL.STRINGS

-- Overleven. De skill staat bewust uit in de boom, maar moet bewaard blijven.
STRINGS.SKILLTREE.WILSON.WILSON_SURVIVAL_TITLE     = "I Will Survive"
STRINGS.SKILLTREE.WILSON.WILSON_SURVIVAL_DESC      =
"Attuning to a Meat Effigy costs no health. Respawn from a Meat Effigy with full health, hunger, and sanity."

----------------------------------------------------------------------------------
-- I Will Survive: gratis afstemmen op de effigy + volledig herstel na een herrijzenis via de effigy
AddPrefabPostInit("resurrectionstatue", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    local orig_cost = inst.components.attunable.onattunecostfn

    local function CostWrapper(effigy, player)
        if player and player.prefab == "wilson"
            and player.components.skilltreeupdater
            and player.components.skilltreeupdater:IsActivated("wilson_survival") then
            return true
        end
        return orig_cost and orig_cost(effigy, player)
    end

    inst.components.attunable:SetOnAttuneCostFn(CostWrapper)

    -- onbuilt haalt de kostenfunctie tijdelijk weg en zet haar terug; daarna opnieuw inpakken
    inst:ListenForEvent("onbuilt", function(effigy)
        orig_cost = inst.components.attunable.onattunecostfn
        inst.components.attunable:SetOnAttuneCostFn(CostWrapper)
    end)

    inst:ListenForEvent("activateresurrection", function(effigy, player)
        if player and player:IsValid() and player.prefab == "wilson" then
            local stu = player.components.skilltreeupdater
            if stu and stu:IsActivated("wilson_survival") then
                -- DoTaskInTime(0), zodat CommonActualRez eerst draait (hervat honger/sanity)
                player:DoTaskInTime(0, function(player)
                    if not player:IsValid() then return end
                    if player.components.health then
                        player.components.health:SetCurrentHealth(player.components.health:GetMaxWithPenalty())
                    end
                    if player.components.hunger then
                        player.components.hunger:SetPercent(1)
                    end
                    if player.components.sanity then
                        player.components.sanity:SetPercent(1)
                    end
                end)
            end
        end
    end)
end)
