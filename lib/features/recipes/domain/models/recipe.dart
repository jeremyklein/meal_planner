import 'ingredient.dart';

class Recipe {
  final int? id;
  final String name;
  final String description;
  final List<Ingredient> ingredients;
  final List<String> instructions;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Recipe({
    this.id,
    required this.name,
    required this.description,
    required this.ingredients,
    required this.instructions,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.createdAt,
    required this.updatedAt,
  });

  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  // Convert Recipe to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'ingredients': ingredients.map((i) => i.toJsonString()).join('|||'),
      'instructions': instructions.join('|||'),
      'prepTimeMinutes': prepTimeMinutes,
      'cookTimeMinutes': cookTimeMinutes,
      'servings': servings,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create Recipe from Map (database retrieval)
  factory Recipe.fromMap(Map<String, dynamic> map) {
    final ingredientsStr = map['ingredients'] as String;
    List<Ingredient> parsedIngredients;

    try {
      // Try to parse as structured ingredients
      parsedIngredients = ingredientsStr
          .split('|||')
          .where((s) => s.isNotEmpty)
          .map((s) => Ingredient.fromJsonString(s))
          .toList();
    } catch (e) {
      // Fallback: if parsing fails, treat as plain text (backwards compatibility)
      parsedIngredients = ingredientsStr
          .split('|||')
          .where((s) => s.isNotEmpty)
          .map((s) => Ingredient(
                name: s,
                quantity: 1,
                unit: 'piece',
              ))
          .toList();
    }

    return Recipe(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      ingredients: parsedIngredients,
      instructions: (map['instructions'] as String).split('|||'),
      prepTimeMinutes: map['prepTimeMinutes'] as int,
      cookTimeMinutes: map['cookTimeMinutes'] as int,
      servings: map['servings'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  // Create a copy with updated fields
  Recipe copyWith({
    int? id,
    String? name,
    String? description,
    List<Ingredient>? ingredients,
    List<String>? instructions,
    int? prepTimeMinutes,
    int? cookTimeMinutes,
    int? servings,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      cookTimeMinutes: cookTimeMinutes ?? this.cookTimeMinutes,
      servings: servings ?? this.servings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Recipe(id: $id, name: $name, servings: $servings, totalTime: $totalTimeMinutes min)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Recipe &&
        other.id == id &&
        other.name == name &&
        other.description == description;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode ^ description.hashCode;
  }
}
