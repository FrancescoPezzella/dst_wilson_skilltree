local STRINGS    = GLOBAL.STRINGS
local Ingredient = GLOBAL.Ingredient

-- Shadow Pouch skill strings
STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_TITLE     = "Shadow Pouch"
STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_DESC      =
"Craft a Shadow Pouch with 12 slots. Food inside spoils faster, but turns into Nightmare Fuel instead of Rot."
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
    { Ingredient("purebrilliance", 2), Ingredient("moonrocknugget", 4), Ingredient("nitre", 2) },
    GLOBAL.TECH.NONE,
    {
        builder_tag = "lunar_pouch_crafter",
        atlas = "images/inventoryimages/lunar_pouch_smol.xml",
        image = "lunar_pouch_smol.tex"
    },
    { "CHARACTER" })

-- Examine quotes. GENERIC is Wilson's own speech; other characters fall back to it.
STRINGS.CHARACTERS.GENERIC.DESCRIBE.SHADOW_POUCH = "The shadows have infused it with dark potential."
STRINGS.CHARACTERS.GENERIC.DESCRIBE.LUNAR_POUCH  = "It seems to slow the passage of time for whatever is inside."
