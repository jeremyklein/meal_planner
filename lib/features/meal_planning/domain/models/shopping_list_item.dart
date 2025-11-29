class ShoppingListItem {
  final String ingredient;
  final int count; // How many times this ingredient appears across all recipes
  final Map<String, int> recipeOccurrences; // Recipe name -> number of times it appears
  bool isChecked;

  ShoppingListItem({
    required this.ingredient,
    required this.count,
    required this.recipeOccurrences,
    this.isChecked = false,
  });

  int get recipeCount => recipeOccurrences.length;

  List<String> get recipeNames => recipeOccurrences.keys.toList();

  @override
  String toString() {
    return 'ShoppingListItem(ingredient: $ingredient, count: $count, recipes: ${recipeOccurrences.length})';
  }
}
