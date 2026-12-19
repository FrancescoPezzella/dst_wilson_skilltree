-- Constanten van de balansmeter, gelijk aan de verhoudingen van de wortox_balance-animatie (die bank hergebruiken we)
local MIN_GAP             = 20
local HAND_BAR_LENGTH     = 182 - MIN_GAP * 2
local HAND_BAR_HEIGHT     = 20
local HAND_BAR_ANGLE_RAW  = math.atan2(HAND_BAR_HEIGHT, HAND_BAR_LENGTH)
local HAND_BAR_ANGLE_Y    = math.sin(HAND_BAR_ANGLE_RAW)

local function UpdateToken(token, diff, instant, nice, MAX_TOKENS, affinitytype)
    if not nice then diff = -diff end

    local tokenstate = diff > MAX_TOKENS and token.tokenindex == MAX_TOKENS and "overcharged"
                    or diff >= token.tokenindex and "on"
                    or "off"
    if affinitytype and token.tokenindex == 1 then
        tokenstate = affinitytype
        if affinitytype == "lunar" then
            local OFF = 0.1
            token:GetAnimState():SetAddColour(OFF, OFF, OFF, 0)
            token:GetAnimState():SetMultColour(1, 1, 1, 1)
        else
            local M = 0.6
            token:GetAnimState():SetAddColour(0, 0, 0, 0)
            token:GetAnimState():SetMultColour(M, M, M, 1)
        end
        token.bar:Hide()
    else
        token:GetAnimState():SetAddColour(0, 0, 0, 0)
        token:GetAnimState():SetMultColour(1, 1, 1, 1)
        token.bar:Show()
    end

    if instant then token.tokenstate = tokenstate end

    if token.tokenstate ~= tokenstate then
        if tokenstate == "lunar" then
            if token:GetAnimState():IsCurrentAnimation("token_to_on") or token:GetAnimState():IsCurrentAnimation("token_on") then
                token:GetAnimState():PlayAnimation("token_lunar")
            else
                token:GetAnimState():PlayAnimation("token_to_lunar")
                token:GetAnimState():PushAnimation("token_lunar")
            end
        elseif tokenstate == "shadow" then
            if token:GetAnimState():IsCurrentAnimation("token_to_on") or token:GetAnimState():IsCurrentAnimation("token_on") then
                token:GetAnimState():PlayAnimation("token_shadow")
            else
                token:GetAnimState():PlayAnimation("token_to_shadow")
                token:GetAnimState():PushAnimation("token_shadow")
            end
        elseif tokenstate == "overcharged" then
            token:GetAnimState():PlayAnimation("token_on_to_glow")
            token:GetAnimState():PushAnimation("token_glow")
        elseif tokenstate == "on" then
            if token:GetAnimState():IsCurrentAnimation("token_on_to_glow") or token:GetAnimState():IsCurrentAnimation("token_glow") then
                token:GetAnimState():PlayAnimation("token_glow_to_on")
                token:GetAnimState():PushAnimation("token_on")
            else
                token:GetAnimState():PlayAnimation("token_to_on")
                token:GetAnimState():PushAnimation("token_on")
                token.bar:GetAnimState():PlayAnimation(nice and "swish_toleft" or "swish_toright")
            end
        else
            token:GetAnimState():PlayAnimation("token_to_off")
            token:GetAnimState():PushAnimation("token_off")
            token.bar:GetAnimState():PlayAnimation(nice and "swish_toright" or "swish_toleft")
        end
        token.tokenstate = tokenstate
    else
        if tokenstate == "lunar" then
            token:GetAnimState():PlayAnimation("token_lunar")
        elseif tokenstate == "shadow" then
            token:GetAnimState():PlayAnimation("token_shadow")
        elseif tokenstate == "overcharged" then
            token:GetAnimState():PlayAnimation("token_glow")
        elseif tokenstate == "on" then
            token:GetAnimState():PlayAnimation("token_on")
        else
            token:GetAnimState():PlayAnimation("token_off")
        end
    end
end

local function CustomIcon(tex_name)
    local atlas = "images/skilltree/" .. tex_name .. ".xml"
    local tex   = tex_name .. ".tex"
    return {
        init = function(button, root, fromfrontend, prefabname, activatedskills)
            -- Onthoud welke ringtexture is gezet, zodat onlocked beschikbaar en niet-beschikbaar kan onderscheiden
            local orig_SetTextures = button.SetTextures
            button.SetTextures = function(self_btn, atlas_arg, normal_tex, ...)
                self_btn._current_ring_tex = normal_tex
                return orig_SetTextures(self_btn, atlas_arg, normal_tex, ...)
            end

            local Image = require("widgets/image")
            local icon = button:AddChild(Image(atlas, tex))
            icon:ScaleToSize(28, 28)
            icon:MoveToFront()
            button._skill_icon = icon
        end,
        onlocked = function(button, initial)
            if button._skill_icon then
                -- "selectable.tex" = beschikbaar maar nog niet gekocht > volle kleur
                -- al het andere (unselected.tex) = nog niet beschikbaar > gedimd
                if button._current_ring_tex == "selectable.tex" then
                    button._skill_icon:SetTint(1, 1, 1, 1)
                else
                    button._skill_icon:SetTint(0.4, 0.4, 0.4, 1)
                end
            end
        end,
        onunlocked = function(button, initial)
            if button._skill_icon then button._skill_icon:SetTint(1, 1, 1, 1) end
        end,
    }
end

local ORDERS =
{
    { "inclination", { 0, 235 } },
    { "light",      { -48, 160 } },
    { "alchemy",    { -180, 175 } },
    { "beard",      { 85, 160 } },
    -- { "survival",   { 85, 32 } },
    { "allegiance", { 204, 175 } },
}

local function BuildSkillsData(SkillTreeFns)
    local CUSTOM_FUNCTIONS = {
        GetScientistScore = function(prefab, activatedskills)
            return SkillTreeFns.CountTags(prefab, "scientist", activatedskills) * 1.5
        end,
        GetSurvivalistScore = function(prefab, activatedskills)
            return SkillTreeFns.CountTags(prefab, "survivalist", activatedskills)
        end,
        CalculateInclination = function(scientist, survivalist, affinitytype)
            local diff = scientist - survivalist
            if affinitytype then
                if diff < 0 then diff = diff - 1
                elseif diff > 0 then diff = diff + 1 end
            end
            if math.abs(diff) >= TUNING.SKILLS.WILSON.INCLINATION_THRESHOLD then
                return diff > 0 and "scientist" or "survivalist"
            end
            return nil
        end,
    }

    local skills =
    {
        --------------------------------------------------------------------------
        -- LIGHT (heette eerst TORCH)
        -- Gecombineerd: 100% langere brandtijd + veel grotere straal
        wilson_torch_3 = {
            title = STRINGS.SKILLTREE.WILSON.WILSON_TORCH_3_TITLE,
            desc  = STRINGS.SKILLTREE.WILSON.WILSON_TORCH_3_DESC,
            icon  = "wilson_torch_time_3",
            pos   = { -67, 130 },
            group = "light",
            tags  = { "light", "light1", "survivalist" },
            root  = true,
        },

        -- Fakkel gooien
        wilson_torch_7 = {
            title        = STRINGS.SKILLTREE.WILSON.WILSON_TORCH_7_TITLE,
            desc         = STRINGS.SKILLTREE.WILSON.WILSON_TORCH_7_DESC,
            icon         = "wilson_torch_throw",
            pos          = { -29, 130 },
            group        = "light",
            tags         = { "light", "light1", "survivalist" },
            root         = true,
            defaultfocus = true,
        },

        wilson_light_lock_2 = {
            desc      = STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_LOCK_2_DESC,
            pos       = { -48, 92 },
            group     = "light",
            tags      = { "light", "lock" },
            root      = true,
            lock_open = function(prefabname, activatedskills, readonly)
                return SkillTreeFns.CountTags(prefabname, "light1", activatedskills) >= 1
            end,
            connects  = { "wilson_light_crafting", "wilson_light_refuel", "wilson_light_speed" },
        },

        -- 50% korting op lichtrecepten
        wilson_light_crafting = {
            title              = STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_CRAFTING_TITLE,
            desc               = STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_CRAFTING_DESC,
            button_decorations = CustomIcon("icon-efficient-illumination"),
            pos                = { -86, 54 },
            group              = "light",
            tags               = { "light", "survivalist" },
        },

        -- 50% efficiënter bijvullen van lichtbronnen
        wilson_light_refuel = {
            title              = STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_REFUEL_TITLE,
            desc               = STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_REFUEL_DESC,
            button_decorations = CustomIcon("icon-refueling"),
            pos                = { -48, 54 },
            group              = "light",
            tags               = { "light", "survivalist" },
        },

        -- 10% sneller met een lichtbron uitgerust
        wilson_light_speed = {
            title              = STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_SPEED_TITLE,
            desc               = STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_SPEED_DESC,
            button_decorations = CustomIcon("icon-lightfooted"),
            pos                = { -10, 54 },
            group              = "light",
            tags               = { "light", "survivalist" },
            onactivate         = function(inst, fromload)
                if not fromload then inst:PushEvent("wilson_light_skill_changed") end
            end,
            ondeactivate       = function(inst, fromload)
                if not fromload then inst:PushEvent("wilson_light_skill_changed") end
            end,
        },
        --------------------------------------------------------------------------
        -- ALCHEMY
    }

    do
        -- Vernieuwde alchemy-boom
        skills.wilson_alchemy_1 = {
            title    = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_1_TITLE,
            desc     = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_1_DESC,
            icon     = "wilson_alchemy_1",
            pos      = { -180, 145 },
            group    = "alchemy",
            tags     = { "alchemy", "trans1", "scientist" },
            root     = true,
            connects = { "wilson_alchemy_2", "wilson_alchemy_3", "wilson_alchemy_4" },
        }
        skills.wilson_alchemy_2 = {
            title    = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_2_TITLE,
            desc     = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_2_DESC,
            icon     = "wilson_alchemy_gem_2",
            pos      = { -180, 105 },
            group    = "alchemy",
            tags     = { "alchemy", "trans1", "scientist" },
            connects = { "wilson_alchemy_5" },
        }
        skills.wilson_alchemy_5 = {
            title = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_5_TITLE,
            desc  = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_5_DESC,
            icon  = "wilson_alchemy_gem_3",
            pos   = { -180, 67 },
            group = "alchemy",
            tags  = { "alchemy", "trans1", "scientist" },
        }
        skills.wilson_alchemy_3 = {
            title    = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_3_TITLE,
            desc     = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_3_DESC,
            icon     = "wilson_alchemy_ore_2",
            pos      = { -218, 105 },
            group    = "alchemy",
            tags     = { "alchemy", "trans1", "scientist" },
            connects = { "wilson_alchemy_7" },
        }
        skills.wilson_alchemy_7 = {
            title = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_7_TITLE,
            desc  = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_7_DESC,
            icon  = "wilson_alchemy_ore_3",
            pos   = { -218, 67 },
            group = "alchemy",
            tags  = { "alchemy", "trans1", "scientist" },
        }
        skills.wilson_alchemy_4 = {
            title    = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_4_TITLE,
            desc     = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_4_DESC,
            icon     = "wilson_alchemy_iky_2",
            pos      = { -142, 105 },
            group    = "alchemy",
            tags     = { "alchemy", "trans1", "scientist" },
            connects = { "wilson_alchemy_9" },
        }
        skills.wilson_alchemy_9 = {
            title = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_9_TITLE,
            desc  = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_9_DESC,
            icon  = "wilson_alchemy_iky_3",
            pos   = { -142, 67 },
            group = "alchemy",
            tags  = { "alchemy", "trans1", "scientist" },
        }
        -- Lock voor de boss-transmutaties
        skills.wilson_alchemy_6 = {
            desc      = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_6_LOCK_DESC,
            pos       = { -218, 17 },
            group     = "alchemy",
            tags      = { "alchemy", "lock" },
            root      = true,
            lock_open = function(prefabname, activatedskills, readonly)
                return SkillTreeFns.CountTags(prefabname, "trans1", activatedskills) >= 3
            end,
            connects  = { "wilson_alchemy_8" },
        }
        -- Boss-transmutaties I
        skills.wilson_alchemy_8 = {
            title              = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_8_TITLE,
            desc               = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_8_DESC,
            button_decorations = CustomIcon("icon-boss-deerclops"),
            pos                = { -180, 17 },
            group              = "alchemy",
            tags               = { "alchemy", "scientist" },
            connects           = { "wilson_alchemy_10" },
        }
        -- Boss-transmutaties II
        skills.wilson_alchemy_10 = {
            title              = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_10_TITLE,
            desc               = STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_10_DESC,
            button_decorations = CustomIcon("icon-boss-moose"),
            pos                = { -142, 17 },
            group              = "alchemy",
            tags               = { "alchemy", "scientist" },
        }
    end -- alchemy

    --------------------------------------------------------------------------
    -- BEARD
    skills.wilson_beard_3 = {
        title = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_3_TITLE,
        desc  = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_3_DESC,
        icon  = "wilson_beard_insulation_3",
        pos   = { 47, 130 },
        group = "beard",
        tags  = { "beard", "beard1", "survivalist" },
        root  = true,
    }

    skills.wilson_beard_6 = {
        title        = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_6_TITLE,
        desc         = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_6_DESC,
        icon         = "wilson_beard_speed_3",
        pos          = { 85, 130 },
        group        = "beard",
        tags         = { "beard", "beard1", "survivalist" },
        root         = true,
        onactivate   = function(inst, fromload)
            if not fromload then inst:PushEvent("wilson_beard_skill_changed") end
        end,
        ondeactivate = function(inst, fromload)
            if not fromload then inst:PushEvent("wilson_beard_skill_changed") end
        end,
    }

    skills.wilson_beard_shaved = {
        title              = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_SHAVED_TITLE,
        desc               = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_SHAVED_DESC,
        button_decorations = CustomIcon("icon-shaven"),
        pos                = { 123, 130 },
        group              = "beard",
        tags               = { "beard", "beard1", "survivalist" },
        root               = true,
    }

    skills.wilson_beard_beast = {
        title              = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_BEAST_TITLE,
        desc               = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_BEAST_DESC,
        button_decorations = CustomIcon("icon-beast"),
        pos                = { 66, 92 },
        group              = "beard",
        tags               = { "beard", "beard1", "survivalist" },
        root               = true,
        onactivate         = function(inst, fromload)
            if not fromload then inst:PushEvent("wilson_beard_skill_changed") end
            inst:DoTaskInTime(0, function() inst:PushEvent("wilson_beard_bits_changed") end)
        end,
        ondeactivate       = function(inst, fromload)
            if not fromload then inst:PushEvent("wilson_beard_skill_changed") end
            if inst.components.combat then
                inst.components.combat.externaldamagetakenmultipliers:RemoveModifier(inst, "wilson_beard_beast")
            end
        end,
    }

    skills.wilson_beard_goop = {
        title              = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_GOOP_TITLE,
        desc               = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_GOOP_DESC,
        button_decorations = CustomIcon("icon-goop"),
        pos                = { 104, 92 },
        group              = "beard",
        tags               = { "beard", "beard1", "survivalist" },
        root               = true,
    }

    skills.wilson_beard_lock_1 = {
        desc      = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_1_LOCK_DESC,
        pos       = { 47, 42 },
        group     = "beard",
        tags      = { "beard", "lock" },
        root      = true,
        lock_open = function(prefabname, activatedskills, readonly)
            return SkillTreeFns.CountTags(prefabname, "beard1", activatedskills) >= 3
        end,
        connects  = { "wilson_beard_7" },
    }

    skills.wilson_beard_7 = {
        title        = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_7_TITLE,
        desc         = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_7_DESC,
        icon         = "wilson_beard_inventory",
        pos          = { 85, 42 },
        group        = "beard",
        tags         = { "beard", "survivalist" },
        connects     = { "wilson_beard_chilly" },
        onactivate   = function(inst, fromload)
            if inst.components.beard then
                inst.components.beard:UpdateBeardInventory()
            end
            if not fromload then inst:PushEvent("wilson_beard_skill_changed") end
        end,
        ondeactivate = function(inst, fromload)
            if inst.components.beard then
                inst.components.beard:UpdateBeardInventory()
            end
            if not fromload then inst:PushEvent("wilson_beard_skill_changed") end
        end,
    }

    skills.wilson_beard_chilly = {
        title              = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_CHILLY_TITLE,
        desc               = STRINGS.SKILLTREE.WILSON.WILSON_BEARD_CHILLY_DESC,
        button_decorations = CustomIcon("icon-chilly"),
        pos                = { 123, 42 },
        group              = "beard",
        tags               = { "beard", "survivalist" },
        onactivate         = function(inst, fromload)
            if not fromload then inst:PushEvent("wilson_beard_skill_changed") end
        end,
        ondeactivate       = function(inst, fromload)
            if not fromload then inst:PushEvent("wilson_beard_skill_changed") end
        end,
    }

    --------------------------------------------------------------------------
    -- SURVIVAL (staat bewust uit, niet verwijderen: misschien later weer nodig)
    -- skills.wilson_survival = {
    --     title              = STRINGS.SKILLTREE.WILSON.WILSON_SURVIVAL_TITLE,
    --     desc               = STRINGS.SKILLTREE.WILSON.WILSON_SURVIVAL_DESC,
    --     button_decorations = CustomIcon("icon-survival"),
    --     pos                = { 85, 2 },
    --     group              = "survival",
    --     tags               = { "survival", "survivalist" },
    --     root               = true,
    -- }

    --------------------------------------------------------------------------
    -- ALLEGIANCE (bovenste lock verwijderd: affiniteiten hangen nu alleen af van verslagen bazen)
    skills.wilson_allegiance_lock_2 = {
        desc      = STRINGS.SKILLTREE.ALLEGIANCE_LOCK_2_DESC,
        pos       = { 204 - 22 + 2, 145 },
        group     = "allegiance",
        tags      = { "allegiance", "lock" },
        root      = true,
        lock_open = function(prefabname, activatedskills, readonly)
            if SkillTreeFns.CountTags(prefabname, "lunar_favor", activatedskills) > 0 then
                return false
            end
            if readonly then return "question" end
            return TheGenericKV:GetKV("fuelweaver_killed") == "1"
        end,
        connects  = { "wilson_allegiance_shadow" },
    }

    skills.wilson_allegiance_shadow = {
        title        = STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_SHADOW_TITLE,
        desc         = STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_SHADOW_DESC,
        icon         = "wilson_favor_shadow",
        pos          = { 204 - 22 + 2, 101 },
        group        = "allegiance",
        tags         = { "allegiance", "shadow", "shadow_favor" },
        locks        = { "wilson_allegiance_lock_2" },
        onactivate   = function(inst, fromload)
            inst:AddTag("player_shadow_aligned")
            local damagetyperesist = inst.components.damagetyperesist
            if damagetyperesist then
                damagetyperesist:AddResist("shadow_aligned", inst, TUNING.SKILLS.WILSON_ALLEGIANCE_SHADOW_RESIST,
                    "wilson_allegiance_shadow")
            end
            local damagetypebonus = inst.components.damagetypebonus
            if damagetypebonus then
                damagetypebonus:AddBonus("lunar_aligned", inst, TUNING.SKILLS.WILSON_ALLEGIANCE_VS_LUNAR_BONUS,
                    "wilson_allegiance_shadow")
            end
        end,
        ondeactivate = function(inst, fromload)
            inst:RemoveTag("player_shadow_aligned")
            local damagetyperesist = inst.components.damagetyperesist
            if damagetyperesist then
                damagetyperesist:RemoveResist("shadow_aligned", inst, "wilson_allegiance_shadow")
            end
            local damagetypebonus = inst.components.damagetypebonus
            if damagetypebonus then
                damagetypebonus:RemoveBonus("lunar_aligned", inst, "wilson_allegiance_shadow")
            end
        end,
        connects     = { "wilson_shadow_pouch" },
    }

    skills.wilson_shadow_pouch = {
        title              = STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_TITLE,
        desc               = STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_DESC,
        button_decorations = CustomIcon("shadow_pouch_wilson"),
        pos                = { 204 - 22 + 2, 55 },
        group              = "allegiance",
        tags               = { "allegiance", "shadow" },
        onactivate         = function(inst, fromload) inst:AddTag("shadow_pouch_crafter") end,
        ondeactivate       = function(inst, fromload) inst:RemoveTag("shadow_pouch_crafter") end,
    }

    skills.wilson_allegiance_lock_3 = {
        desc      = STRINGS.SKILLTREE.ALLEGIANCE_LOCK_3_DESC,
        pos       = { 204 + 22 + 2, 145 },
        group     = "allegiance",
        tags      = { "allegiance", "lock" },
        root      = true,
        lock_open = function(prefabname, activatedskills, readonly)
            if SkillTreeFns.CountTags(prefabname, "shadow_favor", activatedskills) > 0 then
                return false
            end
            if readonly then return "question" end
            return TheGenericKV:GetKV("celestialchampion_killed") == "1"
        end,
        connects  = { "wilson_allegiance_lunar" },
    }

    skills.wilson_allegiance_lunar = {
        title        = STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_LUNAR_TITLE,
        desc         = STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_LUNAR_DESC,
        icon         = "wilson_favor_lunar",
        pos          = { 204 + 22 + 2, 101 },
        group        = "allegiance",
        tags         = { "allegiance", "lunar", "lunar_favor" },
        locks        = { "wilson_allegiance_lock_3" },
        onactivate   = function(inst, fromload)
            inst:AddTag("player_lunar_aligned")
            local damagetyperesist = inst.components.damagetyperesist
            if damagetyperesist then
                damagetyperesist:AddResist("lunar_aligned", inst, TUNING.SKILLS.WILSON_ALLEGIANCE_LUNAR_RESIST,
                    "wilson_allegiance_lunar")
            end
            local damagetypebonus = inst.components.damagetypebonus
            if damagetypebonus then
                damagetypebonus:AddBonus("shadow_aligned", inst, TUNING.SKILLS.WILSON_ALLEGIANCE_VS_SHADOW_BONUS,
                    "wilson_allegiance_lunar")
            end
        end,
        ondeactivate = function(inst, fromload)
            inst:RemoveTag("player_lunar_aligned")
            local damagetyperesist = inst.components.damagetyperesist
            if damagetyperesist then
                damagetyperesist:RemoveResist("lunar_aligned", inst, "wilson_allegiance_lunar")
            end
            local damagetypebonus = inst.components.damagetypebonus
            if damagetypebonus then
                damagetypebonus:RemoveBonus("shadow_aligned", inst, "wilson_allegiance_lunar")
            end
        end,
        connects     = { "wilson_lunar_pouch" },
    }

    skills.wilson_lunar_pouch = {
        title              = STRINGS.SKILLTREE.WILSON.WILSON_LUNAR_POUCH_TITLE,
        desc               = STRINGS.SKILLTREE.WILSON.WILSON_LUNAR_POUCH_DESC,
        button_decorations = CustomIcon("lunar_pouch_wilson"),
        pos                = { 204 + 22 + 2, 55 },
        group              = "allegiance",
        tags               = { "allegiance", "lunar" },
        onactivate         = function(inst, fromload) inst:AddTag("lunar_pouch_crafter") end,
        ondeactivate       = function(inst, fromload) inst:RemoveTag("lunar_pouch_crafter") end,
    }

    --------------------------------------------------------------------------
    -- BALANSMETER
    skills.wilson_inclination_meter = {
        title        = STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_METER_TITLE,
        desc         = STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_METER_DESC,
        icon         = "wortox_scales",
        pos          = { 0, 190 },
        group        = "inclination",
        infographic  = true,
        root         = true,
        defaultfocus = true,
        forced_focus = {
            left  = "wilson_inclination_scientist",
            right = "wilson_inclination_survivalist",
        },
        button_decorations = {
            init = function(button, root, fromfrontend, prefabname, activatedskills)
                local UIAnim = require("widgets/uianim")
                local Widget = require("widgets/widget")

                local scientist    = CUSTOM_FUNCTIONS.GetScientistScore(prefabname, activatedskills)
                local survivalist  = CUSTOM_FUNCTIONS.GetSurvivalistScore(prefabname, activatedskills)
                local affinitytype = activatedskills and (
                    activatedskills["wilson_allegiance_shadow"] and "shadow" or
                    activatedskills["wilson_allegiance_lunar"]  and "lunar"  or nil
                )
                local diff = scientist - survivalist
                if affinitytype then
                    if diff < 0 then diff = diff - 1
                    elseif diff > 0 then diff = diff + 1 end
                end
                local MAX_TOKENS = TUNING.SKILLS.WILSON.INCLINATION_THRESHOLD

                local tokens_sci, tokens_sur = {}, {}
                button.tokens_sci, button.tokens_sur = tokens_sci, tokens_sur

                local tokenlayer = button:AddChild(Widget())
                button.tokenlayer = tokenlayer

                local function CreateToken(i, is_scientist)
                    local token = tokenlayer:AddChild(UIAnim())
                    token.tokenindex = i
                    token:GetAnimState():SetBank("wortox_balance")
                    token:GetAnimState():SetBuild("wortox_balance")
                    local xoffset  = ((i - 0.5) * HAND_BAR_LENGTH) / MAX_TOKENS + MIN_GAP
                    local yoffset  = xoffset * HAND_BAR_ANGLE_Y
                    token:SetPosition(is_scientist and -xoffset or xoffset, yoffset)
                    token:SetScale(0.6)
                    token:SetClickable(false)
                    local bar = button:AddChild(UIAnim())
                    token.bar = bar
                    bar:MoveToBack()
                    bar:GetAnimState():SetBank("wortox_balance")
                    bar:GetAnimState():SetBuild("wortox_balance")
                    bar:SetScale(0.2, 0.15)
                    local baroffsetx  = xoffset - (0.5 * HAND_BAR_LENGTH) / MAX_TOKENS
                    local baroffsety  = baroffsetx * HAND_BAR_ANGLE_Y
                    local barrotation = HAND_BAR_ANGLE_RAW * RADIANS
                    bar:SetPosition(is_scientist and -baroffsetx or baroffsetx, baroffsety)
                    bar:SetRotation(is_scientist and barrotation or -barrotation)
                    bar:SetClickable(false)
                    UpdateToken(token, diff, true, is_scientist, MAX_TOKENS, affinitytype)
                    return token
                end

                for i = 1, MAX_TOKENS do
                    table.insert(tokens_sci, CreateToken(i, true))
                    table.insert(tokens_sur, CreateToken(i, false))
                end
            end,
            onskillschanged = function(button, skillname, fromfrontend, prefabname, activatedskills)
                local scientist    = CUSTOM_FUNCTIONS.GetScientistScore(prefabname, activatedskills)
                local survivalist  = CUSTOM_FUNCTIONS.GetSurvivalistScore(prefabname, activatedskills)
                local affinitytype = activatedskills and (
                    activatedskills["wilson_allegiance_shadow"] and "shadow" or
                    activatedskills["wilson_allegiance_lunar"]  and "lunar"  or nil
                )
                local diff = scientist - survivalist
                if affinitytype then
                    if diff < 0 then diff = diff - 1
                    elseif diff > 0 then diff = diff + 1 end
                end
                local MAX_TOKENS = TUNING.SKILLS.WILSON.INCLINATION_THRESHOLD
                local instant    = activatedskills == nil
                for i = 1, MAX_TOKENS do
                    if instant then
                        button.tokens_sci[i].tokenstate = nil
                        button.tokens_sur[i].tokenstate = nil
                    end
                    UpdateToken(button.tokens_sci[i], diff, instant, true,  MAX_TOKENS, affinitytype)
                    UpdateToken(button.tokens_sur[i], diff, instant, false, MAX_TOKENS, affinitytype)
                end
            end,
        },
    }

    skills.wilson_inclination_scientist = {
        title        = STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SCIENTIST_TITLE,
        desc         = STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SCIENTIST_DESC,
        button_decorations = CustomIcon("wilson_scientist"),
        pos          = { -176, 218 },
        group        = "inclination",
        tags         = { "lock" },
        infographic  = true,
        root         = true,
        forced_focus = { right = "wilson_inclination_meter" },
        lock_open    = function(prefabname, activatedskills, readonly)
            local sci = CUSTOM_FUNCTIONS.GetScientistScore(prefabname, activatedskills)
            local sur = CUSTOM_FUNCTIONS.GetSurvivalistScore(prefabname, activatedskills)
            local aff = activatedskills and (
                activatedskills["wilson_allegiance_shadow"] and "shadow" or
                activatedskills["wilson_allegiance_lunar"]  and "lunar"  or nil
            )
            return CUSTOM_FUNCTIONS.CalculateInclination(sci, sur, aff) == "scientist"
        end,
    }

    skills.wilson_inclination_survivalist = {
        title              = STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SURVIVALIST_TITLE,
        desc               = STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SURVIVALIST_DESC,
        button_decorations = CustomIcon("wilson_survivalist"),
        pos          = { 176, 218 },
        group        = "inclination",
        tags         = { "lock" },
        infographic  = true,
        root         = true,
        forced_focus = { left = "wilson_inclination_meter" },
        lock_open    = function(prefabname, activatedskills, readonly)
            local sci = CUSTOM_FUNCTIONS.GetScientistScore(prefabname, activatedskills)
            local sur = CUSTOM_FUNCTIONS.GetSurvivalistScore(prefabname, activatedskills)
            local aff = activatedskills and (
                activatedskills["wilson_allegiance_shadow"] and "shadow" or
                activatedskills["wilson_allegiance_lunar"]  and "lunar"  or nil
            )
            return CUSTOM_FUNCTIONS.CalculateInclination(sci, sur, aff) == "survivalist"
        end,
    }

    return {
        SKILLS           = skills,
        ORDERS           = ORDERS,
        CUSTOM_FUNCTIONS = CUSTOM_FUNCTIONS,
    }
end

return BuildSkillsData
