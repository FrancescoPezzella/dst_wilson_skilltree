local AllRecipes = GLOBAL.AllRecipes

local DISABLED_SKILL                                 = "wilson_alchemy_disabled"
function SetIngredients(recname, ingredients)
    local r = AllRecipes[recname]
    if r then r.ingredients = ingredients end
end
function SetBuilderSkill(recname, skill)
    local r = AllRecipes[recname]
    if r then r.builder_skill = skill end
end
function DisableRecipe(recname)
    SetBuilderSkill(recname, DISABLED_SKILL)
    -- Haalt het recept uit CRAFTING_FILTERS.CHARACTER.recipes EN bouwt default_sort_values opnieuw op
    -- (table.invert van de array). Wie de array met de hand aanpast en dat overslaat, krijgt botsende
    -- posities in het craftingmenu voor recepten die onder dezelfde naam terugkomen en voor elk
    -- recept dat daarna wordt toegevoegd.
    RemoveRecipeFromFilter(recname, "CHARACTER")
end
function AddTransmute(name, ingredients, builder_skill, product, image)
    AddRecipe2(name, ingredients, GLOBAL.TECH.NONE, {
        product       = product,
        image         = image or (product .. ".tex"),
        builder_skill = builder_skill,
        description   = name,
    }, { "CHARACTER" })
end
