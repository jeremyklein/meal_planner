import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../domain/models/meal_plan.dart';

class MealPlanRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  static const String _tableName = 'meal_plans';

  // Create a new meal plan
  Future<MealPlan> create(MealPlan mealPlan) async {
    final db = await _dbHelper.database;
    final id = await db.insert(_tableName, mealPlan.toMap());
    return mealPlan.copyWith(id: id);
  }

  // Read a single meal plan by ID
  Future<MealPlan?> readById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return MealPlan.fromMap(maps.first);
    }
    return null;
  }

  // Read all meal plans
  Future<List<MealPlan>> readAll() async {
    final db = await _dbHelper.database;
    const orderBy = 'date ASC, mealType ASC';
    final result = await db.query(_tableName, orderBy: orderBy);
    return result.map((map) => MealPlan.fromMap(map)).toList();
  }

  // Get meal plans for a specific date
  Future<List<MealPlan>> getByDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dateOnly = DateTime(date.year, date.month, date.day);
    final nextDay = dateOnly.add(const Duration(days: 1));

    final result = await db.query(
      _tableName,
      where: 'date >= ? AND date < ?',
      whereArgs: [dateOnly.toIso8601String(), nextDay.toIso8601String()],
      orderBy: 'mealType ASC',
    );
    return result.map((map) => MealPlan.fromMap(map)).toList();
  }

  // Get meal plans for a date range
  Future<List<MealPlan>> getByDateRange(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day).add(const Duration(days: 1));

    final result = await db.query(
      _tableName,
      where: 'date >= ? AND date < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date ASC, mealType ASC',
    );
    return result.map((map) => MealPlan.fromMap(map)).toList();
  }

  // Get meal plans for a specific recipe
  Future<List<MealPlan>> getByRecipeId(int recipeId) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      _tableName,
      where: 'recipeId = ?',
      whereArgs: [recipeId],
      orderBy: 'date ASC',
    );
    return result.map((map) => MealPlan.fromMap(map)).toList();
  }

  // Update a meal plan
  Future<int> update(MealPlan mealPlan) async {
    final db = await _dbHelper.database;
    return db.update(
      _tableName,
      mealPlan.toMap(),
      where: 'id = ?',
      whereArgs: [mealPlan.id],
    );
  }

  // Delete a meal plan
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete all meal plans for a specific date
  Future<int> deleteByDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dateOnly = DateTime(date.year, date.month, date.day);
    final nextDay = dateOnly.add(const Duration(days: 1));

    return await db.delete(
      _tableName,
      where: 'date >= ? AND date < ?',
      whereArgs: [dateOnly.toIso8601String(), nextDay.toIso8601String()],
    );
  }

  // Delete all meal plans
  Future<int> deleteAll() async {
    final db = await _dbHelper.database;
    return await db.delete(_tableName);
  }

  // Get count of meal plans
  Future<int> count() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM $_tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
