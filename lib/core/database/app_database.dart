import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Owns the SQLite connection and schema. Master data (recipes, ingredient
/// catalog) is seeded on first open; user data tables start empty.
class AppDatabase {
  AppDatabase({this.factoryOverride, this.pathOverride});

  /// Test hook: inject a custom [DatabaseFactory] (e.g. ffi in-memory).
  final DatabaseFactory? factoryOverride;

  /// Test hook: override the database path (e.g. inMemoryDatabasePath).
  final String? pathOverride;

  static const _dbName = 'suljanggo.db';
  static const schemaVersion = 1;

  Database? _db;

  Future<Database> get database async {
    return _db ??= await _open();
  }

  Future<Database> _open() async {
    final factory = factoryOverride ?? databaseFactory;
    final path =
        pathOverride ?? p.join(await factory.getDatabasesPath(), _dbName);
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();

    batch.execute('''
      CREATE TABLE meta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    batch.execute('''
      CREATE TABLE ingredients (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        is_alcoholic INTEGER NOT NULL,
        aliases TEXT NOT NULL,
        purchase_priority INTEGER NOT NULL,
        parent_ingredient_id TEXT,
        substitute_ingredient_ids TEXT NOT NULL,
        source TEXT NOT NULL
      )
    ''');

    batch.execute('''
      CREATE TABLE recipes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        image_asset_path TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        alcohol_by_volume_min REAL NOT NULL,
        alcohol_by_volume_max REAL NOT NULL,
        base_ingredient_id TEXT NOT NULL,
        glass_type TEXT NOT NULL,
        method TEXT NOT NULL,
        source TEXT NOT NULL
      )
    ''');

    batch.execute('''
      CREATE TABLE recipe_ingredients (
        recipe_id TEXT NOT NULL,
        ingredient_id TEXT NOT NULL,
        amount_text TEXT NOT NULL,
        role TEXT NOT NULL,
        position INTEGER NOT NULL,
        PRIMARY KEY (recipe_id, ingredient_id, role),
        FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
      )
    ''');

    batch.execute('''
      CREATE TABLE recipe_steps (
        recipe_id TEXT NOT NULL,
        step_order INTEGER NOT NULL,
        text TEXT NOT NULL,
        PRIMARY KEY (recipe_id, step_order),
        FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
      )
    ''');

    batch.execute('''
      CREATE TABLE recipe_tags (
        recipe_id TEXT NOT NULL,
        tag TEXT NOT NULL,
        kind TEXT NOT NULL,
        position INTEGER NOT NULL,
        PRIMARY KEY (recipe_id, tag, kind),
        FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
      )
    ''');

    // User data.
    batch.execute('''
      CREATE TABLE user_ingredients (
        instance_id TEXT PRIMARY KEY,
        ingredient_id TEXT NOT NULL,
        product_name TEXT,
        abv REAL,
        photo_path TEXT,
        added_at TEXT,
        memo TEXT
      )
    ''');

    batch.execute('''
      CREATE TABLE favorites (
        recipe_id TEXT PRIMARY KEY
      )
    ''');

    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
