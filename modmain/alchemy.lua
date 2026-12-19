local STRINGS    = GLOBAL.STRINGS
local Ingredient = GLOBAL.Ingredient

-- Disabled vanilla transmute recipes not used in this mod
DisableRecipe("transmute_purplegem")
DisableRecipe("transmute_beardhair")
DisableRecipe("transmute_beefalowool")
DisableRecipe("transmute_houndstooth")
DisableRecipe("transmute_boneshard")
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
