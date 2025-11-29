import '../../features/meal_planning/domain/models/meal_plan.dart';
import '../../features/meal_planning/domain/models/shopping_list_item.dart';
import '../../features/recipes/domain/models/recipe.dart';

class ShoppingListService {
  /// Generate a shopping list from meal plans and recipes
  static List<ShoppingListItem> generateShoppingList(
    List<MealPlan> mealPlans,
    List<Recipe> recipes,
  ) {
    // Map to store (ingredient name + unit) -> (recipe name -> quantity)
    final Map<String, Map<String, double>> ingredientQuantities = {};
    final Map<String, String> ingredientUnits = {}; // Store the unit for each ingredient

    // Process each meal plan
    for (final mealPlan in mealPlans) {
      // Find the recipe for this meal plan
      final recipe = recipes.where((r) => r.id == mealPlan.recipeId).firstOrNull;

      if (recipe != null) {
        // Add all ingredients from this recipe
        for (final ingredient in recipe.ingredients) {
          final key = '${ingredient.normalizedName}|${ingredient.normalizedUnit}';

          // Store the unit (use first occurrence)
          if (!ingredientUnits.containsKey(key)) {
            ingredientUnits[key] = ingredient.unit;
          }

          if (ingredientQuantities.containsKey(key)) {
            // Ingredient already exists, add quantity for this recipe
            if (ingredientQuantities[key]!.containsKey(recipe.name)) {
              ingredientQuantities[key]![recipe.name] =
                  ingredientQuantities[key]![recipe.name]! + ingredient.quantity;
            } else {
              ingredientQuantities[key]![recipe.name] = ingredient.quantity;
            }
          } else {
            // New ingredient, create entry
            ingredientQuantities[key] = {recipe.name: ingredient.quantity};
          }
        }
      }
    }

    // Convert map to list of ShoppingListItems
    final shoppingList = ingredientQuantities.entries.map((entry) {
      final parts = entry.key.split('|');
      final ingredientName = parts[0];
      final unit = ingredientUnits[entry.key] ?? parts[1];

      // Calculate total quantity across all recipes
      final totalQuantity = entry.value.values.reduce((a, b) => a + b);

      // Convert recipe quantities to counts for display
      final recipeOccurrences = <String, int>{};
      entry.value.forEach((recipeName, quantity) {
        recipeOccurrences[recipeName] = quantity.toInt();
      });

      // Format display string with quantity and unit
      final quantityStr = totalQuantity == totalQuantity.toInt()
          ? totalQuantity.toInt().toString()
          : totalQuantity.toStringAsFixed(1);

      final displayName = '$quantityStr $unit $ingredientName';

      return ShoppingListItem(
        ingredient: displayName,
        count: totalQuantity.toInt(),
        recipeOccurrences: recipeOccurrences,
      );
    }).toList();

    // Sort alphabetically by ingredient name (without quantity/unit)
    shoppingList.sort((a, b) {
      // Extract ingredient name from display string (after quantity and unit)
      final aName = a.ingredient.split(' ').skip(2).join(' ');
      final bName = b.ingredient.split(' ').skip(2).join(' ');
      return aName.compareTo(bName);
    });

    return shoppingList;
  }
}
