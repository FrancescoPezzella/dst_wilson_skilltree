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
    -- Removes from CRAFTING_FILTERS.CHARACTER.recipes AND rebuilds default_sort_values
    -- (table.invert of the array). Doing the array removal by hand and skipping that
    -- rebuild is what caused recipes re-registered under the same name, and any recipe
    -- added afterward, to get scrambled/colliding sort positions in the crafting menu.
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
