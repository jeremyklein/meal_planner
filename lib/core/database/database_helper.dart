import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('meal_planner.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    // Create recipes table
    await db.execute('''
      CREATE TABLE recipes (
        id $idType,
        name $textType,
        description $textType,
        ingredients $textType,
        instructions $textType,
        prepTimeMinutes $integerType,
        cookTimeMinutes $integerType,
        servings $integerType,
        createdAt $textType,
        updatedAt $textType
      )
    ''');

    // Create meal_plans table
    await db.execute('''
      CREATE TABLE meal_plans (
        id $idType,
        recipeId $integerType,
        date $textType,
        mealType $integerType,
        servings $integerType,
        createdAt $textType,
        FOREIGN KEY (recipeId) REFERENCES recipes (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
      const textType = 'TEXT NOT NULL';
      const integerType = 'INTEGER NOT NULL';

      await db.execute('''
        CREATE TABLE meal_plans (
          id $idType,
          recipeId $integerType,
          date $textType,
          mealType $integerType,
          servings $integerType,
          createdAt $textType,
          FOREIGN KEY (recipeId) REFERENCES recipes (id) ON DELETE CASCADE
        )
      ''');
    }
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }

  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'meal_planner.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
