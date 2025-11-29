import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_helper.dart';
import '../../domain/models/recipe.dart';

class RecipeRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  static const String _tableName = 'recipes';

  // Create a new recipe
  Future<Recipe> create(Recipe recipe) async {
    final db = await _dbHelper.database;
    final id = await db.insert(_tableName, recipe.toMap());
    return recipe.copyWith(id: id);
  }

  // Read a single recipe by ID
  Future<Recipe?> readById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Recipe.fromMap(maps.first);
    }
    return null;
  }

  // Read all recipes
  Future<List<Recipe>> readAll() async {
    final db = await _dbHelper.database;
    const orderBy = 'updatedAt DESC';
    final result = await db.query(_tableName, orderBy: orderBy);
    return result.map((map) => Recipe.fromMap(map)).toList();
  }

  // Search recipes by name
  Future<List<Recipe>> searchByName(String query) async {
    final db = await _dbHelper.database;
    final result = await db.query(
      _tableName,
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name ASC',
    );
    return result.map((map) => Recipe.fromMap(map)).toList();
  }

  // Update a recipe
  Future<int> update(Recipe recipe) async {
    final db = await _dbHelper.database;
    return db.update(
      _tableName,
      recipe.toMap(),
      where: 'id = ?',
      whereArgs: [recipe.id],
    );
  }

  // Delete a recipe
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete all recipes (useful for testing)
  Future<int> deleteAll() async {
    final db = await _dbHelper.database;
    return await db.delete(_tableName);
  }

  // Get count of recipes
  Future<int> count() async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM $_tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
