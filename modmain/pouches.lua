local STRINGS    = GLOBAL.STRINGS
local Ingredient = GLOBAL.Ingredient

-- Teksten van de skill Shadow Pouch
STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_TITLE     = "Shadow Pouch"
STRINGS.SKILLTREE.WILSON.WILSON_SHADOW_POUCH_DESC      =
"Craft a Shadow Pouch with 12 slots. Food inside spoils faster, but perished items turn into Nightmare Fuel."
-- Teksten van de skill Lunar Pouch
STRINGS.SKILLTREE.WILSON.WILSON_LUNAR_POUCH_TITLE      = "Lunar Pouch"
STRINGS.SKILLTREE.WILSON.WILSON_LUNAR_POUCH_DESC       =
"Craft a Lunar Pouch with 10 slots. Food spoils 50% slower and the pouch grants +2 sanity per minute while worn."

-- Registreer de widgetparameters, zodat de client-replica ze op prefabnaam vindt
local containers                                       = GLOBAL.require("containers")
containers.params["shadow_pouch"]                      = containers.params["piggyback"]

-- Lunar Pouch: 10 vakken. Vanilla heeft geen "2x5"-achtergrond, dus we gebruiken het hogere
-- 2x6-frame van Piggyback en vullen alleen de eerste 5 rijen (10 vakken).
-- De omlijning van de onderste rij is alleen decoratie.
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

-- Item Shadow Pouch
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

-- Item Lunar Pouch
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

-- Wat Wilson zegt bij onderzoeken (alleen client)
local wilson_describe = GLOBAL.STRINGS.CHARACTERS.WILSON and GLOBAL.STRINGS.CHARACTERS.WILSON.DESCRIBE
if wilson_describe then
    wilson_describe.SHADOW_POUCH = "The shadows have infused it with dark potential."
    wilson_describe.LUNAR_POUCH  = "It seems to slow the passage of time for whatever is inside."
end
