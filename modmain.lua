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
-- Alignment tuning
GLOBAL.TUNING.SKILLS.WILSON = GLOBAL.TUNING.SKILLS.WILSON or {}
GLOBAL.TUNING.SKILLS.WILSON.INCLINATION_THRESHOLD    = 3
GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_CRAFT_CHANCE   = 0.10
GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_SANITY_PENALTY = -10
GLOBAL.TUNING.SKILLS.WILSON.SURVIVALIST_STAT_BONUS   = 25

-- Inclination meter strings
STRINGS.SKILLTREE.PANELS.INCLINATION                          = ""
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_METER_TITLE       = "Research Balance"
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_METER_DESC        =
    "Skills in the Alchemy tree lean Wilson toward Scientific mastery. " ..
    "Skills in the Light, Beard, and Survival trees lean him toward Survival expertise."
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SCIENTIST_TITLE   = "Scientist"
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SCIENTIST_DESC    =
    "Wilson's scientific rigor pays off! When crafting inventory items, " ..
    "there is a 10% chance to produce a free duplicate. " ..
    "This costs 10 Sanity and does not apply to Transmutations."
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SURVIVALIST_TITLE = "Survivalist"
STRINGS.SKILLTREE.WILSON.WILSON_INCLINATION_SURVIVALIST_DESC  =
    "Wilson's survival expertise grows! " ..
    "Maximum Health, Hunger, and Sanity are each increased by 25."

STRINGS.SKILLTREE.PANELS.LIGHT                       = "LIGHT"

STRINGS.SKILLTREE.WILSON.WILSON_TORCH_3_TITLE        = "Torch Specialist"
STRINGS.SKILLTREE.WILSON.WILSON_TORCH_3_DESC         = "Wilson's torches burn 100% longer and emit a greatly expanded light radius."
-- Rate modifier 0.5 = burns at 50% speed = 2x duration = 100% longer
GLOBAL.TUNING.SKILLS.WILSON_TORCH_3                  = 0.5

STRINGS.SKILLTREE.WILSON.WILSON_TORCH_7_DESC         =
"Uses a scientifically formulated trajectory to always land right side up. Due to unknown reasons, Torches last twice as long when on the ground."

STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_LOCK_2_DESC    = "Unlock at least 1 Light skill to access these."
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_CRAFTING_TITLE = "Efficient Illumination"
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_CRAFTING_DESC  = "Light tab recipes cost 50% fewer resources."
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_REFUEL_TITLE   = "Masterful Refueling"
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_REFUEL_DESC    =
"Wilson refuels light sources (lanterns, campfires etc) 50 % more efficiently."
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_SPEED_TITLE    = "Light-Footed"
STRINGS.SKILLTREE.WILSON.WILSON_LIGHT_SPEED_DESC     =
"Wilson moves 10% faster while a light item is equipped in any slot (does not stack with multiple light items)."
----------------------------------------------------------------------------------
-- Alchemy
----------------------------------------------------------------------------------
local DISABLED_SKILL                                 = "wilson_alchemy_disabled"
local function SetIngredients(recname, ingredients)
    local r = AllRecipes[recname]
    if r then r.ingredients = ingredients end
end
local function SetBuilderSkill(recname, skill)
    local r = AllRecipes[recname]
    if r then r.builder_skill = skill end
end
local function DisableRecipe(recname)
    SetBuilderSkill(recname, DISABLED_SKILL)
    -- Removes from CRAFTING_FILTERS.CHARACTER.recipes AND rebuilds default_sort_values
    -- (table.invert of the array). Doing the array removal by hand and skipping that
    -- rebuild is what caused recipes re-registered under the same name, and any recipe
    -- added afterward, to get scrambled/colliding sort positions in the crafting menu.
    RemoveRecipeFromFilter(recname, "CHARACTER")
end
local function AddTransmute(name, ingredients, builder_skill, product, image)
    AddRecipe2(name, ingredients, GLOBAL.TECH.NONE, {
        product       = product,
        image         = image or (product .. ".tex"),
        builder_skill = builder_skill,
        description   = name,
    }, { "CHARACTER" })
end

-- Disabled vanilla transmute recipes not used in this mod
DisableRecipe("transmute_purplegem")
DisableRecipe("transmute_beardhair")
DisableRecipe("transmute_houndstooth")
DisableRecipe("transmute_poop")
DisableRecipe("transmute_flint")
DisableRecipe("transmute_rocks")
DisableRecipe("transmute_goldnugget")
DisableRecipe("transmute_cutstone")
DisableRecipe("transmute_moonrocknugget")
DisableRecipe("transmute_nightmarefuel")
DisableRecipe("transmute_moonglass_charged")

-- Transmute Basics (alchemy_1)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_1_DESC =
    "Transform 2 Twigs into a Log.\n" ..
    "Transform a Log into 2 Twigs."
SetIngredients("transmute_log", { Ingredient("twigs", 2) })

-- Transmute Gems I (alchemy_2)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_2_DESC =
    "Transform a Red Gem into a Blue Gem.\n" ..
    "Transform a Blue Gem into a Red Gem.\n" ..
    "Transform 2 Purple Gems into an Orange Gem."
STRINGS.RECIPE_DESC.TRANSMUTE_ORANGEGEM = "Transmute Purple Gems into an Orange Gem."
SetIngredients("transmute_bluegem", { Ingredient("redgem", 1) })
SetIngredients("transmute_redgem", { Ingredient("bluegem", 1) })
SetIngredients("transmute_orangegem", { Ingredient("purplegem", 2) })
SetBuilderSkill("transmute_orangegem", "wilson_alchemy_2")

-- Transmute Gems II (alchemy_5)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_5_TITLE = "Transmute Gems II"
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_5_DESC  =
    "Transform 2 Orange Gems into a Yellow Gem.\n" ..
    "Transform 2 Yellow Gems into a Green Gem.\n" ..
    "Transform 6 Gems of different colors into an Iridescent Gem."
STRINGS.RECIPE_DESC.TRANSMUTE_YELLOWGEM         = "Transmute Orange Gems into a Yellow Gem."
SetIngredients("transmute_yellowgem", { Ingredient("orangegem", 2) })
SetIngredients("transmute_greengem", { Ingredient("yellowgem", 2) })
SetBuilderSkill("transmute_greengem", "wilson_alchemy_5")
SetBuilderSkill("transmute_opalpreciousgem", "wilson_alchemy_5")

-- Transmute Rare I (alchemy_3)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_3_TITLE = "Transmute Rare I"
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_3_DESC  =
    "Transform 2 Gold Nuggets into Nitre.\n" ..
    "Transform Cut Stone into Marble.\n" ..
    "Transform 2 Carrots into a Bunny Puff."
STRINGS.RECIPE_DESC.TRANSMUTE_NITRE             = "Transmute Gold Nuggets into Nitre."
STRINGS.RECIPE_DESC.TRANSMUTE_MANRABBIT_TAIL    = "Transmute Carrots into a Bunny Puff."
DisableRecipe("transmute_nitre")
DisableRecipe("transmute_marble")
AddTransmute("transmute_nitre",  { Ingredient("goldnugget", 2) }, "wilson_alchemy_3", "nitre")
AddTransmute("transmute_marble", { Ingredient("cutstone", 1) },   "wilson_alchemy_3", "marble")
AddTransmute("transmute_manrabbit_tail", { Ingredient("carrot", 2) }, "wilson_alchemy_3", "manrabbit_tail")

-- Transmute Rare II (alchemy_7)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_7_TITLE = "Transmute Rare II"
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_7_DESC  =
    "Transform a Volt Goat Horn into a Walrus Tusk.\n" ..
    "Transform a Pig Skin and 2 Beard Hair into Steel Wool.\n" ..
    "Transform 20 Logs into a Living Log."
STRINGS.RECIPE_DESC.TRANSMUTE_WALRUS_TUSK       = "Transmute a Volt Goat Horn into a Walrus Tusk."
STRINGS.RECIPE_DESC.TRANSMUTE_STEELWOOL         = "Transmute Pig Skin and Beard Hair into Steel Wool."
STRINGS.RECIPE_DESC.TRANSMUTE_LIVINGLOG         = "Transmute Logs into a Living Log."
AddTransmute("transmute_walrus_tusk", { Ingredient("lightninggoathorn", 1) }, "wilson_alchemy_7", "walrus_tusk")
AddTransmute("transmute_steelwool", { Ingredient("pigskin", 1), Ingredient("beardhair", 2) }, "wilson_alchemy_7",
    "steelwool")
AddTransmute("transmute_livinglog", { Ingredient("log", 20) }, "wilson_alchemy_7", "livinglog")

-- Transmute Icky I (alchemy_4)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_4_DESC =
    "Transform 2 Monster Meat into a Meat.\n" ..
    "Transform a Meat into 2 Morsels.\n" ..
    "Transform 2 Frog Legs into a Drumstick."
STRINGS.RECIPE_DESC.TRANSMUTE_MEAT             = "Transmute Monster Meat into Meat."
STRINGS.RECIPE_DESC.TRANSMUTE_DRUMSTICK        = "Transmute Frog Legs into a Drumstick."
DisableRecipe("transmute_meat")
DisableRecipe("transmute_smallmeat")
AddTransmute("transmute_meat", { Ingredient("monstermeat", 2) }, "wilson_alchemy_4", "meat")
AddRecipe2("transmute_smallmeat", { Ingredient("meat", 1) }, GLOBAL.TECH.NONE, {
    product       = "smallmeat",
    numtogive     = 2,
    image         = "smallmeat.tex",
    builder_skill = "wilson_alchemy_4",
    description   = "transmute_smallmeat",
}, { "CHARACTER" })
AddTransmute("transmute_drumstick", { Ingredient("froglegs", 2) }, "wilson_alchemy_4", "drumstick")

-- Transmute Icky II (alchemy_9)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_9_TITLE             = "Transmute Icky II"
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_9_DESC              =
    "Transform 2 Butterfly Wings into Moon Moth Wings.\n" ..
    "Transform Glommer Wings into 2 Glommer Goop.\n" ..
    "Transform 2 Slurtle Slime into Milky Whites."
STRINGS.RECIPE_DESC.TRANSMUTE_MOONBUTTERFLYWINGS            = "Transmute Butterfly Wings into Moon Moth Wings."
STRINGS.RECIPE_DESC.TRANSMUTE_GLOMMERFUEL_FROM_GLOMMERWINGS = "Transmute Glommer Wings into Glommer Goop."
STRINGS.RECIPE_DESC.TRANSMUTE_MILKYWHITES                   = "Transmute Slurtle Slime into Milky Whites."
AddTransmute("transmute_moonbutterflywings",
    { Ingredient("butterflywings", 2) }, "wilson_alchemy_9", "moonbutterflywings")
AddRecipe2("transmute_glommerfuel_from_glommerwings",
    { Ingredient("glommerwings", 1) }, GLOBAL.TECH.NONE, {
        product       = "glommerfuel",
        numtogive     = 2,
        image         = "glommerfuel.tex",
        builder_skill = "wilson_alchemy_9",
        description   = "transmute_glommerfuel_from_glommerwings",
    }, { "CHARACTER" })
AddTransmute("transmute_milkywhites",
    { Ingredient("slurtleslime", 2) }, "wilson_alchemy_9", "milkywhites")

-- Boss Transmute Lock (alchemy_6)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_6_LOCK_DESC              = "Unlock at least 3 Transmute skills to access these."

-- Transmute Boss I (alchemy_8)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_8_TITLE                  = "Transmute Boss I"
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_8_DESC                   =
    "Transform a Thick Fur into a Deerclops Eyeball.\n" ..
    "Transform a Deerclops Eyeball into 10 Down Feathers.\n" ..
    "Transform 2 Down Feathers into a Malbatross Feather."
STRINGS.RECIPE_DESC.TRANSMUTE_BEARGER_FUR_TO_DEERCLOPS_EYEBALL   = "Transmute Thick Fur into Deerclops Eyeball."
STRINGS.RECIPE_DESC.TRANSMUTE_DEERCLOPS_EYEBALL_TO_GOOSE_FEATHER = "Transmute Deerclops Eyeball into Down Feathers."
STRINGS.RECIPE_DESC.TRANSMUTE_MALBATROSS_FEATHER_FROM_GOOSE      = "Transmute Down Feathers into a Malbatross Feather."
AddTransmute("transmute_bearger_fur_to_deerclops_eyeball",
    { Ingredient("bearger_fur", 1) }, "wilson_alchemy_8", "deerclops_eyeball")
AddRecipe2("transmute_deerclops_eyeball_to_goose_feather",
    { Ingredient("deerclops_eyeball", 1) }, GLOBAL.TECH.NONE, {
        product       = "goose_feather",
        numtogive     = 10,
        image         = "goose_feather.tex",
        builder_skill = "wilson_alchemy_8",
        description   = "transmute_deerclops_eyeball_to_goose_feather",
    }, { "CHARACTER" })
AddTransmute("transmute_malbatross_feather_from_goose",
    { Ingredient("goose_feather", 2) }, "wilson_alchemy_8", "malbatross_feather")

-- Transmute Boss II (alchemy_10)
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_10_TITLE             = "Transmute Boss II"
STRINGS.SKILLTREE.WILSON.WILSON_ALCHEMY_10_DESC              =
    "Transform 10 Down Feathers into a Dragonfly Scale.\n" ..
    "Transform a Dragonfly Scale into a Thick Fur.\n" ..
    "Transform a Malbatross Feather into 2 Down Feathers."
STRINGS.RECIPE_DESC.TRANSMUTE_GOOSE_FEATHER_TO_DRAGON_SCALES = "Transmute Down Feathers into Dragonfly Scale."
STRINGS.RECIPE_DESC.TRANSMUTE_DRAGON_SCALES_TO_BEARGER_FUR   = "Transmute Dragonfly Scale into Thick Fur."
STRINGS.RECIPE_DESC.TRANSMUTE_GOOSE_FEATHER_FROM_MALBATROSS  = "Transmute a Malbatross Feather into Down Feathers."
AddTransmute("transmute_goose_feather_to_dragon_scales",
    { Ingredient("goose_feather", 10) }, "wilson_alchemy_10", "dragon_scales")
AddTransmute("transmute_dragon_scales_to_bearger_fur",
    { Ingredient("dragon_scales", 1) }, "wilson_alchemy_10", "bearger_fur")
AddRecipe2("transmute_goose_feather_from_malbatross",
    { Ingredient("malbatross_feather", 1) }, GLOBAL.TECH.NONE, {
        product       = "goose_feather",
        numtogive     = 2,
        image         = "goose_feather.tex",
        builder_skill = "wilson_alchemy_10",
        description   = "transmute_goose_feather_from_malbatross",
    }, { "CHARACTER" })


-- Allegiance transmutes (skill-gated by shadow / lunar allegiance)
STRINGS.RECIPE_DESC.TRANSMUTE_HORRORFUEL_FROM_NIGHTMAREFUEL    = "Transmute Nightmare Fuel into Pure Horror."
STRINGS.RECIPE_DESC.TRANSMUTE_MOONGLASS_CHARGED_FROM_MOONGLASS = "Transmute Moon Shards into Infused Moon Shards."
-- Recreated (not SetIngredients) to fix crafting-menu order — see CLAUDE.md.
DisableRecipe("transmute_horrorfuel")
DisableRecipe("transmute_dreadstone")
DisableRecipe("transmute_purebrilliance")
AddRecipe2("transmute_horrorfuel", { Ingredient("dreadstone", 1) }, GLOBAL.TECH.NONE, {
    product       = "horrorfuel",
    numtogive     = 2,
    image         = "horrorfuel.tex",
    builder_skill = "wilson_allegiance_shadow",
    description   = "transmute_horrorfuel",
}, { "CHARACTER" })
AddTransmute("transmute_dreadstone", { Ingredient("horrorfuel", 2) }, "wilson_allegiance_shadow", "dreadstone")
AddTransmute("transmute_purebrilliance", { Ingredient("moonglass_charged", 2) }, "wilson_allegiance_lunar",
    "purebrilliance")
AddTransmute("transmute_horrorfuel_from_nightmarefuel",
    { Ingredient("nightmarefuel", 8) }, "wilson_allegiance_shadow", "horrorfuel")
AddTransmute("transmute_moonglass_charged_from_moonglass",
    { Ingredient("moonglass", 3) }, "wilson_allegiance_lunar", "moonglass_charged")

STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_LOCK_1_DESC = "Learn 10 skills to unlock."
STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_SHADOW_DESC =
    "The Queen will reward your loyalty with the secrets of Shadow Transmutation. " ..
    "Give Pure Horror to the Shadow Queen through a Thulecite Medallion to temporarily satisfy her desire and call of the shadows."
STRINGS.SKILLTREE.WILSON.WILSON_ALLEGIANCE_LUNAR_DESC  =
    "The Cryptic Founder will reward your curiosity with the secrets of Lunar Transmutation. " ..
    "Offer Pure Brilliance to the Moon God through his portal (the Moon Dial) to fight against the darkness."

-- Shadow Pouch skill strings
STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_TITLE     = "Shadow Pouch"
STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_DESC      =
"Craft a Shadow Pouch with 12 slots. Food inside spoils faster, but perished items turn into Nightmare Fuel."
-- Lunar Pouch skill strings
STRINGS.SKILLTREE.WILSON.WILSON_LUNAR_POUCH_TITLE      = "Lunar Pouch"
STRINGS.SKILLTREE.WILSON.WILSON_LUNAR_POUCH_DESC       =
"Craft a Lunar Pouch with 10 slots. Food spoils 50% slower and the pouch grants +2 sanity per minute while worn."

-- Register container widget params so the client replica can find them by prefab name
local containers                                       = GLOBAL.require("containers")
containers.params["shadow_pouch"]                      = containers.params["piggyback"]

-- Lunar Pouch: 10 slots. There's no vanilla "2x5" pack background, so reuse
-- Piggyback's taller 2x6 frame and only populate its first 5 rows (10 slots) —
-- the bottom row's background outline stays decorative/unused.
local lunar_pouch_params =
{
    widget =
    {
        slotpos   = {},
        animbank  = containers.params.piggyback.widget.animbank,
        animbuild = containers.params.piggyback.widget.animbuild,
        pos       = containers.params.piggyback.widget.pos,
    },
    issidewidget = containers.params.piggyback.issidewidget,
    type         = containers.params.piggyback.type,
    openlimit    = containers.params.piggyback.openlimit,
}
for y = 0, 4 do
    table.insert(lunar_pouch_params.widget.slotpos, GLOBAL.Vector3(-162, -75 * y + 170, 0))
    table.insert(lunar_pouch_params.widget.slotpos, GLOBAL.Vector3(-162 + 75, -75 * y + 170, 0))
end
containers.params["lunar_pouch"] = lunar_pouch_params

-- Shadow Pouch item
GLOBAL.STRINGS.NAMES.SHADOW_POUCH                      = "Shadow Pouch"
GLOBAL.STRINGS.RECIPE_DESC.SHADOW_POUCH                = "A dark pouch cursed by the shadows."
AddRecipe2("shadow_pouch",
    { Ingredient("horrorfuel", 2), Ingredient("livinglog", 1), Ingredient("nitre", 2) },
    GLOBAL.TECH.NONE,
    {
        builder_tag = "shadow_pouch_crafter",
        atlas = "images/inventoryimages/shadow_pouch_smol.xml",
        image = "shadow_pouch_smol.tex"
    },
    { "CHARACTER" })

-- Lunar Pouch item
GLOBAL.STRINGS.NAMES.LUNAR_POUCH       = "Lunar Pouch"
GLOBAL.STRINGS.RECIPE_DESC.LUNAR_POUCH = "A celestial pouch blessed by the moon."
AddRecipe2("lunar_pouch",
    { Ingredient("purebrilliance", 2), Ingredient("moonrock", 4), Ingredient("nitre", 2) },
    GLOBAL.TECH.NONE,
    {
        builder_tag = "lunar_pouch_crafter",
        atlas = "images/inventoryimages/lunar_pouch_smol.xml",
        image = "lunar_pouch_smol.tex"
    },
    { "CHARACTER" })

-- Wilson examine quotes (client-side only)
local wilson_describe = GLOBAL.STRINGS.CHARACTERS.WILSON and GLOBAL.STRINGS.CHARACTERS.WILSON.DESCRIBE
if wilson_describe then
    wilson_describe.SHADOW_POUCH = "The shadows have infused it with dark potential."
    wilson_describe.LUNAR_POUCH  = "It seems to slow the passage of time for whatever is inside."
end
----------------------------------------------------------------------------------
-- Beard
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_3_TITLE      = "Beard Insulation"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_3_DESC       = "Wilson's beard provides 70% more insulation against cold."
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_6_TITLE      = "Beard Growth"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_6_DESC       = "Wilson's beard grows significantly faster."
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_SHAVED_TITLE = "Clean Shaven"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_SHAVED_DESC  =
"Shaving grants an additional 40 sanity (50 total) and 50% more Beard Hair."

STRINGS.SKILLTREE.WILSON.WILSON_BEARD_BEAST_TITLE  = "Beast of a Man"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_BEAST_DESC   =
"Gain 2.5%, 5%, or 7.5% protection against physical damage based on your beard's length (stage 1/2/3)."
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_GOOP_TITLE   = "Five o' Clock Shadow"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_GOOP_DESC    =
"Consume Glommer's Goop, Milky Whites, or Phlegm to instantly grow your beard to the next level."

STRINGS.SKILLTREE.WILSON.WILSON_BEARD_1_LOCK_DESC  = "Unlock at least 3 Beard skills to access these."
-- Beard storage skill unchanged
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_CHILLY_TITLE = "Chilly Beard"
STRINGS.SKILLTREE.WILSON.WILSON_BEARD_CHILLY_DESC  =
"Wilson's beard chills food in the beard inventory, slowing spoilage."

----------------------------------------------------------------------------------
-- Survival
STRINGS.SKILLTREE.WILSON.WILSON_SURVIVAL_TITLE     = "I Will Survive"
STRINGS.SKILLTREE.WILSON.WILSON_SURVIVAL_DESC      =
"Attuning to a Meat Effigy costs no health. Respawn from a Meat Effigy with full health, hunger, and sanity."
----------------------------------------------------------------------------------
-- Light helpers
----------------------------------------------------------------------------------
local LIGHT_RECIPES_LOOKUP                         = {}
for _, name in ipairs({
    "lighter", "torch", "campfire", "portablefirepit_item", "firepit",
    "coldfire", "coldfirepit", "pumpkin_lantern", "minerhat", "molehat",
    "wx78module_nightvision", "lantern", "wx78module_light", "nightstick",
    "nightlight", "winona_spotlight", "winona_spotlight_item",
    "dragonflyfurnace", "mushroom_light", "mushroom_light2",
    "archive_resonator_item",
}) do
    LIGHT_RECIPES_LOOKUP[name] = true
end

local function RefreshLightSpeedBuff(inst)
    local stu = inst.components.skilltreeupdater
    local has_skill = stu and stu:IsActivated("wilson_light_speed")

    local has_light = false
    if has_skill and inst.components.inventory then
        local inv = inst.components.inventory
        for _, slot in ipairs({ EQUIPSLOTS.HANDS, EQUIPSLOTS.HEAD, EQUIPSLOTS.BODY }) do
            local item = inv:GetEquippedItem(slot)
            if item and LIGHT_RECIPES_LOOKUP[item.prefab] then
                has_light = true
                break
            end
        end
    end

    if inst.components.locomotor then
        if has_light then
            inst.components.locomotor:SetExternalSpeedMultiplier(inst, "wilson_light_speed", 1.10)
        else
            inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, "wilson_light_speed")
        end
    end
end

local function WilsonLightRefuelBonus(inst, item, target)
    local stu = inst.components.skilltreeupdater
    if stu and stu:IsActivated("wilson_light_refuel")
        and target and LIGHT_RECIPES_LOOKUP[target.prefab] then
        return 1.5
    end
    return 1
end

-- Torch Throw: double launch distance and halve burn rate when thrown (causes a fun unintended side effect)
-- Torch Specialist: apply expanded radius (TUNING.SKILLS.WILSON_TORCH_6 value) when wilson_torch_3 is active,
-- since we only use one skill node but want both vanilla effects.
AddPrefabPostInit("torch", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    local cp = inst.components.complexprojectile
    local orig_Launch = cp.Launch
    cp.Launch = function(self, targetPos, attacker, owningweapon)
        local has_skill = attacker
            and attacker.components.skilltreeupdater
            and attacker.components.skilltreeupdater:IsActivated("wilson_torch_7")

        local orig_speed = self.horizontalSpeed
        if has_skill then
            self.horizontalSpeed = orig_speed * 2
        end

        orig_Launch(self, targetPos, attacker, owningweapon)

        self.horizontalSpeed = orig_speed

        -- Stacks multiplicatively with the "wilsonskill" modifier set by vanilla OnThrown
        if has_skill and inst.components.fueled then
            inst.components.fueled.rate_modifiers:SetModifier(inst, 0.5, "wilson_torch_7")
        end

        -- Apply expanded radius for Torch Specialist (IgniteTossed already ran, override brightness now)
        local stu = attacker and attacker.components.skilltreeupdater
        if stu and stu:IsActivated("wilson_torch_3") and inst.fires then
            for _, fx in ipairs(inst.fires) do
                fx:SetLightRange(GLOBAL.TUNING.SKILLS.WILSON_TORCH_6)
            end
        end
    end

    local function ApplyTorch3Radius(owner)
        if owner
            and owner.components.skilltreeupdater
            and owner.components.skilltreeupdater:IsActivated("wilson_torch_3")
            and inst.fires then
            for _, fx in ipairs(inst.fires) do
                fx:SetLightRange(GLOBAL.TUNING.SKILLS.WILSON_TORCH_6)
            end
        end
    end

    -- On equip: vanilla RefreshAttunedSkills fires first (sets brightness to 1 since torch_6
    -- isn't a skill node), then "equipped" fires and we override to torch_6 radius value.
    inst:ListenForEvent("equipped", function(inst, data)
        ApplyTorch3Radius(data.owner)
    end)

    -- On skill change: wrap the vanilla refresh callback to also apply our radius.
    local orig_refresh = inst._onskillrefresh
    inst._onskillrefresh = function(owner)
        orig_refresh(owner)
        ApplyTorch3Radius(owner)
    end
end)

----------------------------------------------------------------------------------
-- Beard helpers
----------------------------------------------------------------------------------
local function ApplyShavedSanityBonus(inst)
    local stu = inst.components.skilltreeupdater
    if stu and inst.components.sanity then
        local bonus = 0
        if stu:IsActivated("wilson_beard_shaved") then
            bonus = 40
        end
        if bonus > 0 then
            inst.components.sanity:DoDelta(bonus)
        end
    end
end

local function SpawnBonusBeardHair(beard, bits_before, mult)
    local extra = math.ceil((bits_before - beard.bits) * mult)
    if extra > 0 and beard.prize ~= nil then
        for k = 1, extra do
            local bit = GLOBAL.SpawnPrefab(beard.prize)
            local x, y, z = beard.inst.Transform:GetWorldPosition()
            bit.Transform:SetPosition(x, y + 2, z)
            local speed = 1 + math.random()
            local angle = math.random() * GLOBAL.TWOPI
            bit.Physics:SetVel(speed * math.cos(angle), 2 + math.random() * 3, speed * math.sin(angle))
        end
    end
end

local function RefreshBeastProtection(inst)
    local stu = inst.components.skilltreeupdater
    local combat = inst.components.combat
    if not combat then return end

    if not (stu and stu:IsActivated("wilson_beard_beast")) then
        combat.externaldamagetakenmultipliers:RemoveModifier(inst, "wilson_beard_beast")
        return
    end

    local bits = inst.components.beard and inst.components.beard.bits or 0
    local BITS = GLOBAL.TUNING.WILSON_BEARD_BITS
    if bits >= BITS.LEVEL3 then
        combat.externaldamagetakenmultipliers:SetModifier(inst, 0.925, "wilson_beard_beast")
    elseif bits >= BITS.LEVEL2 then
        combat.externaldamagetakenmultipliers:SetModifier(inst, 0.95, "wilson_beard_beast")
    elseif bits >= BITS.LEVEL1 then
        combat.externaldamagetakenmultipliers:SetModifier(inst, 0.975, "wilson_beard_beast")
    else
        combat.externaldamagetakenmultipliers:RemoveModifier(inst, "wilson_beard_beast")
    end
end

AddComponentPostInit("beard", function(self)
    local orig_Shave = self.Shave
    self.Shave = function(self_beard, who, withwhat)
        local bits_before = self_beard.bits
        local result, reason = orig_Shave(self_beard, who, withwhat)
        if result then
            local stu = self_beard.inst.components.skilltreeupdater
            if stu and stu:IsActivated("wilson_beard_shaved") then
                SpawnBonusBeardHair(self_beard, bits_before, 0.5)
            end
        end
        return result, reason
    end

    local orig_UpdateBeardInventory = self.UpdateBeardInventory
    self.UpdateBeardInventory = function(self_beard)
        orig_UpdateBeardInventory(self_beard)
        self_beard.inst:PushEvent("wilson_beard_bits_changed")
    end
end)

-- Five o' Clock Shadow: eating Glommer's Goop advances beard to next level
local function AdvanceBeardLevel(beard)
    local next_day = nil
    for k in pairs(beard.callbacks) do
        if k > beard.daysgrowth then
            if next_day == nil or k < next_day then
                next_day = k
            end
        end
    end
    if next_day ~= nil then
        beard.daysgrowth = next_day
        local cb = beard.callbacks[next_day]
        if cb then cb(beard.inst, beard.skinname) end
        beard:UpdateBeardInventory()
    end
end

local function GoopEaten(food, eater)
    if eater and eater.prefab == "wilson" then
        local stu = eater.components.skilltreeupdater
        if stu and stu:IsActivated("wilson_beard_goop") then
            local beard = eater.components.beard
            if beard then AdvanceBeardLevel(beard) end
        end
    end
end

local function AddGoopHook(prefab_name)
    AddPrefabPostInit(prefab_name, function(inst)
        if not GLOBAL.TheWorld.ismastersim then return end
        if inst.components.edible then
            local orig_oneaten = inst.components.edible.oneaten
            inst.components.edible.oneaten = function(food, eater)
                if orig_oneaten then orig_oneaten(food, eater) end
                GoopEaten(food, eater)
            end
        end
    end)
end

AddGoopHook("glommerfuel")
AddGoopHook("milkywhites")
AddGoopHook("phlegm")

-- Chilly Beard: tag the beard_sack with "fridge" + "nocool"
local function RefreshChillyTags(beardsack)
    local owner = beardsack.components.inventoryitem and beardsack.components.inventoryitem.owner
    local has_chilly = owner
        and owner.components.skilltreeupdater
        and owner.components.skilltreeupdater:IsActivated("wilson_beard_chilly")

    if has_chilly and not beardsack:HasTag("fridge") then
        beardsack:AddTag("fridge")
        beardsack:AddTag("nocool")
    elseif not has_chilly and beardsack:HasTag("fridge") then
        beardsack:RemoveTag("fridge")
        beardsack:RemoveTag("nocool")
    end
end

-- On rejoin the sack is equipped during inventory load, before skills are activated,
-- and skills then activate with fromload=true. These vanilla events fire on that path too.
local CHILLY_REFRESH_EVENTS = { "ms_skilltreeinitialized", "onactivateskill_server", "ondeactivateskill_server" }

local function BeardSackPostInit(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    inst:ListenForEvent("equipped", function(inst, data)
        RefreshChillyTags(inst)
        if data and data.owner then
            inst._chilly_owner   = data.owner
            inst._chilly_watcher = function() RefreshChillyTags(inst) end
            for _, ev in ipairs(CHILLY_REFRESH_EVENTS) do
                inst:ListenForEvent(ev, inst._chilly_watcher, data.owner)
            end
        end
    end)

    inst:ListenForEvent("unequipped", function(inst, data)
        if inst._chilly_owner and inst._chilly_watcher then
            for _, ev in ipairs(CHILLY_REFRESH_EVENTS) do
                inst:RemoveEventCallback(ev, inst._chilly_watcher, inst._chilly_owner)
            end
            inst._chilly_owner   = nil
            inst._chilly_watcher = nil
        end
        RefreshChillyTags(inst)
    end)
end

AddPrefabPostInit("beard_sack_1", BeardSackPostInit)
AddPrefabPostInit("beard_sack_2", BeardSackPostInit)
AddPrefabPostInit("beard_sack_3", BeardSackPostInit)

----------------------------------------------------------------------------------
-- Alignment: Scientist / Survivalist
----------------------------------------------------------------------------------
local function WilsonGetScientistScore(inst)
    return inst.components.skilltreeupdater:CountSkillTag("scientist") * 1.5
end

local function WilsonGetSurvivalistScore(inst)
    return inst.components.skilltreeupdater:CountSkillTag("survivalist")
end

local function WilsonGetInclination(inst)
    local sci  = WilsonGetScientistScore(inst)
    local sur  = WilsonGetSurvivalistScore(inst)
    local diff = sci - sur
    local stu  = inst.components.skilltreeupdater
    local affinitytype = stu and (
        stu:IsActivated("wilson_allegiance_shadow") and "shadow" or
        stu:IsActivated("wilson_allegiance_lunar")  and "lunar"  or nil
    )
    if affinitytype then
        if diff < 0 then diff = diff - 1
        elseif diff > 0 then diff = diff + 1 end
    end
    if math.abs(diff) >= GLOBAL.TUNING.SKILLS.WILSON.INCLINATION_THRESHOLD then
        return diff > 0 and "scientist" or "survivalist"
    end
    return nil
end

local function WilsonApplySurvivalistBonus(inst, on)
    if on == (inst._wilson_survivalist_applied == true) then return end
    inst._wilson_survivalist_applied = on
    local bonus = GLOBAL.TUNING.SKILLS.WILSON.SURVIVALIST_STAT_BONUS
    local sign  = on and 1 or -1
    if inst.components.health then
        inst.components.health:SetMaxHealth(inst.components.health.maxhealth + sign * bonus)
    end
    if inst.components.hunger then
        inst.components.hunger.max = inst.components.hunger.max + sign * bonus
    end
    if inst.components.sanity then
        inst.components.sanity.max = inst.components.sanity.max + sign * bonus
    end
end

local function WilsonApplyScientistBonus(inst, on)
    if on == (inst._wilson_scientist_applied == true) then return end
    inst._wilson_scientist_applied = on
    if on then
        inst:ListenForEvent("builditem", inst._wilson_builditem_fn)
    else
        inst:RemoveEventCallback("builditem", inst._wilson_builditem_fn)
    end
end

local function WilsonRecalculateAlignment(inst)
    if not inst.components.skilltreeupdater then return end
    local new = WilsonGetInclination(inst)
    if new == inst._wilson_alignment then return end
    inst._wilson_alignment = new
    WilsonApplyScientistBonus(inst,   new == "scientist")
    WilsonApplySurvivalistBonus(inst, new == "survivalist")
end

----------------------------------------------------------------------------------
-- Wilson PostInit
----------------------------------------------------------------------------------
AddPrefabPostInit("wilson", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    -- Alignment state
    inst._wilson_alignment           = nil
    inst._wilson_scientist_applied   = false
    inst._wilson_survivalist_applied = false
    inst._wilson_builditem_fn = function(inst, data)
        if not data or not data.recipe or not data.item then return end
        -- Exclude transmutations (all transmute recipe names start with "transmute_")
        if type(data.recipe.name) == "string" and data.recipe.name:find("^transmute_") then return end
        if math.random() < GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_CRAFT_CHANCE then
            local copy = GLOBAL.SpawnPrefab(data.item.prefab, data.item.skinname, data.item.skin_id)
            if copy then inst.components.inventory:GiveItem(copy) end
            inst.components.sanity:DoDelta(GLOBAL.TUNING.SKILLS.WILSON.SCIENTIST_SANITY_PENALTY)
        end
    end

    inst:ListenForEvent("onactivateskill_server",   function() WilsonRecalculateAlignment(inst) end)
    inst:ListenForEvent("ondeactivateskill_server", function() WilsonRecalculateAlignment(inst) end)
    inst:ListenForEvent("ms_skilltreeinitialized",  function() WilsonRecalculateAlignment(inst) end)

    -- Shaved sanity bonus + protection refresh
    inst:ListenForEvent("shaved", function(inst)
        ApplyShavedSanityBonus(inst)
        RefreshBeastProtection(inst)
    end)

    -- Beast of a Man protection refresh on beard growth
    inst:ListenForEvent("wilson_beard_bits_changed", function(inst)
        RefreshBeastProtection(inst)
    end)

    -- Light speed buff listeners
    inst:ListenForEvent("equip", function(inst) RefreshLightSpeedBuff(inst) end)
    inst:ListenForEvent("unequip", function(inst) RefreshLightSpeedBuff(inst) end)
    inst:ListenForEvent("wilson_light_skill_changed", function(inst)
        RefreshLightSpeedBuff(inst)
    end)

    -- Light refuel bonus via fuelmaster component
    if not inst.components.fuelmaster then
        inst:AddComponent("fuelmaster")
    end
    inst.components.fuelmaster:SetBonusFn(WilsonLightRefuelBonus)

    -- Efficient Illumination: halve ingredient cost for light recipes at build time.
    -- The client-side IngredientMod patch below handles UI display separately.
    local function WithLightDiscount(recname, fn)
        local stu = inst.components.skilltreeupdater
        if recname and LIGHT_RECIPES_LOOKUP[recname]
            and stu and stu:IsActivated("wilson_light_crafting") then
            local recipe = AllRecipes[recname]
            if recipe and recipe.ingredients then
                local orig_ingredients = recipe.ingredients
                local discounted = {}
                for i, ing in ipairs(orig_ingredients) do
                    discounted[i] = Ingredient(ing.type, math.max(1, math.ceil(ing.amount * 0.5)))
                end
                recipe.ingredients = discounted
                local result = fn()
                recipe.ingredients = orig_ingredients
                return result
            end
        end
        return fn()
    end

    local orig_DoBuild = inst.components.builder.DoBuild
    inst.components.builder.DoBuild = function(self, recname, pt, rotation, skin)
        return WithLightDiscount(recname, function()
            return orig_DoBuild(self, recname, pt, rotation, skin)
        end)
    end

    local orig_BufferBuild = inst.components.builder.BufferBuild
    inst.components.builder.BufferBuild = function(self, recname)
        return WithLightDiscount(recname, function()
            return orig_BufferBuild(self, recname)
        end)
    end

    local orig_HasIngredients = inst.components.builder.HasIngredients
    inst.components.builder.HasIngredients = function(self, recipe)
        local recname = type(recipe) == "string" and recipe
            or (recipe ~= nil and recipe.name or nil)
        return WithLightDiscount(recname, function()
            return orig_HasIngredients(self, recipe)
        end)
    end

    -- Deferred so component save data is loaded before we calculate.
    inst:DoTaskInTime(0, function(inst)
        RefreshLightSpeedBuff(inst)
    end)
end)

----------------------------------------------------------------------------------
-- I Will Survive: free effigy attune + clear health penalty on effigy resurrection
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

    -- onbuilt temporarily clears and restores the cost fn; re-wrap after it does
    inst:ListenForEvent("onbuilt", function(effigy)
        orig_cost = inst.components.attunable.onattunecostfn
        inst.components.attunable:SetOnAttuneCostFn(CostWrapper)
    end)

    inst:ListenForEvent("activateresurrection", function(effigy, player)
        if player and player:IsValid() and player.prefab == "wilson" then
            local stu = player.components.skilltreeupdater
            if stu and stu:IsActivated("wilson_survival") then
                -- DoTaskInTime(0) so CommonActualRez runs first (resumes hunger/sanity)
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
----------------------------------------------------------------------------------
-- Skill tree registration
----------------------------------------------------------------------------------
local SkillTreeDefs   = require("prefabs/skilltree_defs")
local BuildSkillsData = require("prefabs/skilltree_wilson_rework")
local data            = BuildSkillsData(SkillTreeDefs.FN)
SkillTreeDefs.CreateSkillTreeFor("wilson", data.SKILLS)
SkillTreeDefs.SKILLTREE_ORDERS["wilson"] = data.ORDERS

----------------------------------------------------------------------------------
-- Allegiance abilities
----------------------------------------------------------------------------------
AddPrefabPostInit("nightmare_timepiece", function(inst)
    -- hide_percentage suppresses fueled's "0% fuel" text (itemtile:SetPercent checks this tag).
    -- Outside ismastersim so the client entity has it in both solo and multiplayer.
    inst:AddTag("hide_percentage")

    if not GLOBAL.TheWorld.ismastersim then return end

    -- rechargeable added upfront so ItemTile creates rechargeframe on construction.
    -- Fully charged (100%) = display hidden. After Discharge(480): 0%→100% Wanda-style radial.
    inst:AddComponent("rechargeable")
    inst.components.rechargeable.onchargedfn = function()
        if inst._peace_owner and inst._peace_owner:IsValid() then
            inst._peace_owner:RemoveTag("shadowdominance")
            inst._peace_owner:RemoveTag("inherentshadowdominance")
            inst._peace_owner:RemoveTag("wilson_shadow_peace_active")
            if inst._peace_owner.components.talker then
                inst._peace_owner.components.talker:Say("The Queen grows restless again.")
            end
        end
        inst._peace_owner = nil
    end

    inst:ListenForEvent("onputininventory", function(inst, owner)
        if inst.components.rechargeable:IsCharged() then return end
        if not owner:HasTag("player_shadow_aligned") then return end
        if inst._peace_owner and inst._peace_owner ~= owner and inst._peace_owner:IsValid() then
            inst._peace_owner:RemoveTag("shadowdominance")
            inst._peace_owner:RemoveTag("inherentshadowdominance")
            inst._peace_owner:RemoveTag("wilson_shadow_peace_active")
        end
        owner:AddTag("shadowdominance")
        owner:AddTag("inherentshadowdominance")
        owner:AddTag("wilson_shadow_peace_active")
        inst._peace_owner = owner
    end)

    inst:ListenForEvent("ondropped", function(inst)
        local owner = inst._peace_owner
        if not owner or not owner:IsValid() then return end
        inst._peace_owner = nil

        -- Only remove the effect if no other active medallion remains in inventory
        local has_other = owner.components.inventory ~= nil and
            owner.components.inventory:FindItem(function(item)
                return item ~= inst
                    and item.prefab == "nightmare_timepiece"
                    and item.components.rechargeable ~= nil
                    and not item.components.rechargeable:IsCharged()
            end) ~= nil

        if not has_other then
            owner:RemoveTag("shadowdominance")
            owner:RemoveTag("inherentshadowdominance")
            owner:RemoveTag("wilson_shadow_peace_active")
        end
    end)

    -- fueled (NIGHTMARE type): makes ADDFUEL action appear when holding horrorfuel.
    -- Same mechanism as applying a light bulb to a lantern. Confirmed working.
    inst:AddComponent("fueled")
    inst.components.fueled.fueltype = GLOBAL.FUELTYPE.NIGHTMARE
    inst.components.fueled.accepting = true

    inst.components.fueled.TakeFuelItem = function(self, fuel_item, giver)
        -- Returning nil here is enough — vanilla ADDFUEL fn gives the item back automatically.
        if fuel_item.prefab ~= "horrorfuel" then return end
        if not giver or not giver:HasTag("player_shadow_aligned") then return end

        if not inst.components.rechargeable:IsCharged() then
            if giver.components.talker then
                giver.components.talker:Say("The Queen is still satisfied.")
            end
            return
        end

        fuel_item:Remove()
        inst.components.rechargeable:Discharge(480)

        giver:AddTag("shadowdominance")
        giver:AddTag("inherentshadowdominance")
        giver:AddTag("wilson_shadow_peace_active")
        inst._peace_owner = giver

        local x, y, z = giver.Transform:GetWorldPosition()
        local fx = GLOBAL.SpawnPrefab("statue_transition_2")
        if fx then fx.Transform:SetPosition(x, y, z) end
        if giver.components.talker then
            giver.components.talker:Say("The Queen is satisfied... for now.")
        end
        return true
    end
end)

AddPrefabPostInit("moondial", function(inst)
    if not GLOBAL.TheWorld.ismastersim then return end

    inst:AddComponent("trader")

    inst.components.trader:SetAcceptTest(function(inst, item, giver, count)
        return item.prefab == "purebrilliance"
            and giver ~= nil
            and giver:HasTag("player_lunar_aligned")
            and GLOBAL.TheWorld.state.moonphase ~= "full"
    end)

    inst.components.trader:SetOnAccept(function(inst, giver, item, count)
        GLOBAL.TheWorld:PushEvent("ms_setmoonphase", { moonphase = "full" })

        local x, y, z = inst.Transform:GetWorldPosition()
        local fx = GLOBAL.SpawnPrefab("statue_transition_2")
        if fx then fx.Transform:SetPosition(x, y, z) end
        if inst.SoundEmitter then
            inst.SoundEmitter:PlaySound("dontstarve/common/together/moondial/fill")
        end

        if giver.components.talker then
            giver.components.talker:Say("The Moon heeds my call.")
        end
    end)

    inst.components.trader:SetOnRefuse(function(inst, giver, item)
        if not giver or not giver.components.talker then return end
        if item.prefab ~= "purebrilliance" then
            giver.components.talker:Say("The Moon God has rejected the offering.")
        elseif GLOBAL.TheWorld.state.moonphase == "full" then
            giver.components.talker:Say("The moon is already full.")
        end
    end)
end)

----------------------------------------------------------------------------------
-- Efficient Illumination (client-side): patch IngredientMod to show halved amounts in the crafting UI for light recipes only.
----------------------------------------------------------------------------------
if not GLOBAL.TheNet:IsDedicated() then
    local _light_discount_for_selected = false

    AddClassPostConstruct("widgets/redux/craftingmenu_ingredients", function(self)
        local orig_SetRecipe = self.SetRecipe
        self.SetRecipe = function(self, recipe)
            local owner = self.owner
            local is_light = recipe ~= nil and LIGHT_RECIPES_LOOKUP[recipe.name]
            local has_skill = owner ~= nil
                and owner.components ~= nil
                and owner.components.skilltreeupdater ~= nil
                and owner.components.skilltreeupdater:IsActivated("wilson_light_crafting")

            _light_discount_for_selected = is_light and has_skill

            -- Patch IngredientMod on the builder replica once. After this, every
            -- call to builder:IngredientMod() returns 0.5 while a light recipe is
            -- selected, covering both the displayed amount and the button check.
            local builder_replica = owner ~= nil and owner.replica ~= nil and owner.replica.builder
            if builder_replica and not builder_replica._wilson_light_mod_patched then
                local orig_IngredientMod = builder_replica.IngredientMod
                builder_replica.IngredientMod = function(self)
                    if _light_discount_for_selected then return 0.5 end
                    return orig_IngredientMod(self)
                end
                builder_replica._wilson_light_mod_patched = true
            end

            return orig_SetRecipe(self, recipe)
        end
        if self.recipe ~= nil then
            self:SetRecipe(self.recipe)
        end
    end)
end
