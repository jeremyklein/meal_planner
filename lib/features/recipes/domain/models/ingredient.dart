class Ingredient {
  final String name;
  final double quantity;
  final String unit;

  const Ingredient({
    required this.name,
    required this.quantity,
    required this.unit,
  });

  // Convert to JSON-like string for database storage
  String toJsonString() {
    return '$quantity|$unit|$name';
  }

  // Create from JSON-like string
  factory Ingredient.fromJsonString(String str) {
    final parts = str.split('|');
    if (parts.length != 3) {
      throw FormatException('Invalid ingredient string: $str');
    }
    return Ingredient(
      quantity: double.parse(parts[0]),
      unit: parts[1],
      name: parts[2],
    );
  }

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'unit': unit,
    };
  }

  // Create from Map
  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      name: map['name'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
    );
  }

  // Display string for UI
  String get displayString {
    // Format quantity nicely (remove .0 for whole numbers)
    final quantityStr = quantity == quantity.toInt()
        ? quantity.toInt().toString()
        : quantity.toString();

    return '$quantityStr $unit $name';
  }

  // For shopping list aggregation - normalize unit to lowercase
  String get normalizedName => name.trim().toLowerCase();
  String get normalizedUnit => unit.trim().toLowerCase();

  Ingredient copyWith({
    String? name,
    double? quantity,
    String? unit,
  }) {
    return Ingredient(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
    );
  }

  @override
  String toString() => displayString;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Ingredient &&
        other.normalizedName == normalizedName &&
        other.quantity == quantity &&
        other.normalizedUnit == normalizedUnit;
  }

  @override
  int get hashCode {
    return normalizedName.hashCode ^ quantity.hashCode ^ normalizedUnit.hashCode;
  }
}

// Common units for the dropdown
class IngredientUnit {
  static const List<String> commonUnits = [
    'cup',
    'cups',
    'tbsp',
    'tsp',
    'oz',
    'lb',
    'g',
    'kg',
    'ml',
    'l',
    'piece',
    'pieces',
    'whole',
    'pinch',
    'dash',
    'to taste',
  ];
}
