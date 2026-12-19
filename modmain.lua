Assets = {
    Asset("IMAGE", "images/skilltree/wilson_skilltree.tex"),
    Asset("ATLAS", "images/skilltree/wilson_skilltree.xml"),
    Asset("IMAGE", "images/skilltree/icon-lightfooted.tex"),
    Asset("ATLAS", "images/skilltree/icon-lightfooted.xml"),
    Asset("IMAGE", "images/skilltree/icon-efficient-illumination.tex"),
    Asset("ATLAS", "images/skilltree/icon-efficient-illumination.xml"),
    Asset("IMAGE", "images/skilltree/icon-refueling.tex"),
    Asset("ATLAS", "images/skilltree/icon-refueling.xml"),
    Asset("IMAGE", "images/skilltree/icon-boss-deerclops.tex"),
    Asset("ATLAS", "images/skilltree/icon-boss-deerclops.xml"),
    Asset("IMAGE", "images/skilltree/icon-boss-moose.tex"),
    Asset("ATLAS", "images/skilltree/icon-boss-moose.xml"),
    Asset("IMAGE", "images/skilltree/icon-shaven.tex"),
    Asset("ATLAS", "images/skilltree/icon-shaven.xml"),
    Asset("IMAGE", "images/skilltree/icon-beast.tex"),
    Asset("ATLAS", "images/skilltree/icon-beast.xml"),
    Asset("IMAGE", "images/skilltree/icon-goop.tex"),
    Asset("ATLAS", "images/skilltree/icon-goop.xml"),
    Asset("IMAGE", "images/skilltree/icon-chilly.tex"),
    Asset("ATLAS", "images/skilltree/icon-chilly.xml"),
    Asset("IMAGE", "images/skilltree/icon-survival.tex"),
    Asset("ATLAS", "images/skilltree/icon-survival.xml"),
    Asset("IMAGE", "images/skilltree/wilson_scientist.tex"),
    Asset("ATLAS", "images/skilltree/wilson_scientist.xml"),
    Asset("IMAGE", "images/skilltree/wilson_survivalist.tex"),
    Asset("ATLAS", "images/skilltree/wilson_survivalist.xml"),
    Asset("IMAGE", "images/skilltree/shadow_pouch_wilson.tex"),
    Asset("ATLAS", "images/skilltree/shadow_pouch_wilson.xml"),
    Asset("IMAGE", "images/skilltree/lunar_pouch_wilson.tex"),
    Asset("ATLAS", "images/skilltree/lunar_pouch_wilson.xml"),

    Asset("ATLAS", "images/shadow_pouch.xml"),
    Asset("IMAGE", "images/shadow_pouch.tex"),
    Asset("ATLAS", "images/inventoryimages/shadow_pouch_smol.xml"),
    Asset("IMAGE", "images/inventoryimages/shadow_pouch_smol.tex"),
    Asset("ANIM", "anim/shadow_pouch.zip"),
    Asset("ATLAS", "images/lunar_pouch.xml"),
    Asset("IMAGE", "images/lunar_pouch.tex"),
    Asset("ATLAS", "images/inventoryimages/lunar_pouch_smol.xml"),
    Asset("IMAGE", "images/inventoryimages/lunar_pouch_smol.tex"),
    Asset("ANIM", "anim/lunar_pouch.zip"),
}

PrefabFiles = {
    "shadow_pouch",
    "lunar_pouch",
}

RegisterSkilltreeBGForCharacter("images/skilltree/wilson_skilltree.xml", "wilson")
----------------------------------------------------------------------------------

local STRINGS    = GLOBAL.STRINGS
local EQUIPSLOTS = GLOBAL.EQUIPSLOTS
local Ingredient = GLOBAL.Ingredient
local AllRecipes = GLOBAL.AllRecipes

-- The "Backpack slot" mod replaces EQUIPSLOTS entirely, dropping BEARD.
-- Restore it so beard_sack.lua doesn't crash when Wilson's beard grows.
if EQUIPSLOTS.BEARD == nil then
    EQUIPSLOTS.BEARD = "beard"
end
----------------------------------------------------------------------------------
modimport("modmain/inclination")

modimport("modmain/light")
----------------------------------------------------------------------------------
-- Alchemy
----------------------------------------------------------------------------------
modimport("modmain/recipe_helpers")

modimport("modmain/alchemy")


modimport("modmain/allegiance")

modimport("modmain/pouches")
----------------------------------------------------------------------------------
modimport("modmain/beard")

----------------------------------------------------------------------------------
modimport("modmain/survival")




----------------------------------------------------------------------------------
-- Skill tree registration
----------------------------------------------------------------------------------
local SkillTreeDefs   = require("prefabs/skilltree_defs")
local BuildSkillsData = require("prefabs/skilltree_wilson_rework")
local data            = BuildSkillsData(SkillTreeDefs.FN)
SkillTreeDefs.CreateSkillTreeFor("wilson", data.SKILLS)
SkillTreeDefs.SKILLTREE_ORDERS["wilson"] = data.ORDERS


