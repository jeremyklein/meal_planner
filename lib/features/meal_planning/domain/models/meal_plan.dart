enum MealType {
  breakfast,
  lunch,
  dinner,
  snack;

  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }
}

class MealPlan {
  final int? id;
  final int recipeId;
  final DateTime date;
  final MealType mealType;
  final int servings;
  final DateTime createdAt;

  const MealPlan({
    this.id,
    required this.recipeId,
    required this.date,
    required this.mealType,
    required this.servings,
    required this.createdAt,
  });

  // Get the date without time component for consistent comparison
  DateTime get dateOnly => DateTime(date.year, date.month, date.day);

  // Convert MealPlan to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'recipeId': recipeId,
      'date': date.toIso8601String(),
      'mealType': mealType.index,
      'servings': servings,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create MealPlan from Map (database retrieval)
  factory MealPlan.fromMap(Map<String, dynamic> map) {
    return MealPlan(
      id: map['id'] as int?,
      recipeId: map['recipeId'] as int,
      date: DateTime.parse(map['date'] as String),
      mealType: MealType.values[map['mealType'] as int],
      servings: map['servings'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  // Create a copy with updated fields
  MealPlan copyWith({
    int? id,
    int? recipeId,
    DateTime? date,
    MealType? mealType,
    int? servings,
    DateTime? createdAt,
  }) {
    return MealPlan(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      date: date ?? this.date,
      mealType: mealType ?? this.mealType,
      servings: servings ?? this.servings,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'MealPlan(id: $id, recipeId: $recipeId, date: $date, mealType: $mealType, servings: $servings)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MealPlan &&
        other.id == id &&
        other.recipeId == recipeId &&
        other.date == date &&
        other.mealType == mealType;
  }

  @override
  int get hashCode {
    return id.hashCode ^ recipeId.hashCode ^ date.hashCode ^ mealType.hashCode;
  }
}
