import 'package:path/path.dart' as path;
import 'package:sqflite_common/sqlite_api.dart' as sqflite;

import 'database_runtime.dart';

class AppDatabase {
  AppDatabase({
    required sqflite.DatabaseFactory databaseFactory,
    required Future<String> Function() databasePathProvider,
    this.databaseName = 'ava_ceram.db',
  }) : _databaseFactory = databaseFactory,
       _databasePathProvider = databasePathProvider;

  factory AppDatabase.forApplication() {
    return AppDatabase(
      databaseFactory: applicationDatabaseFactory,
      databasePathProvider: applicationDatabaseDirectory,
    );
  }

  final sqflite.DatabaseFactory _databaseFactory;
  final Future<String> Function() _databasePathProvider;
  final String databaseName;
  Future<sqflite.Database>? _opening;

  Future<sqflite.Database> get database => _opening ??= _open();

  Future<sqflite.Database> _open() async {
    final directory = await _databasePathProvider();
    return _databaseFactory.openDatabase(
      path.join(directory, databaseName),
      options: sqflite.OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _createSchema,
        onUpgrade: (db, oldVersion, newVersion) async {
          throw UnsupportedError(
            'No migration is defined from schema $oldVersion to $newVersion.',
          );
        },
        onDowngrade: (db, oldVersion, newVersion) async {
          throw UnsupportedError(
            'Database downgrade from schema $oldVersion to $newVersion is not supported.',
          );
        },
      ),
    );
  }

  Future<void> _createSchema(sqflite.Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (length(trim(name)) > 0),
        category TEXT NOT NULL CHECK (length(trim(category)) > 0),
        width_cm INTEGER NOT NULL CHECK (width_cm > 0),
        height_cm INTEGER NOT NULL CHECK (height_cm > 0),
        price_per_m2_toman INTEGER NOT NULL CHECK (price_per_m2_toman >= 0),
        brand TEXT NOT NULL CHECK (length(trim(brand)) > 0),
        faces INTEGER NOT NULL CHECK (faces > 0),
        surface_type TEXT NOT NULL CHECK (length(trim(surface_type)) > 0),
        color_name TEXT NOT NULL CHECK (length(trim(color_name)) > 0),
        color_hex TEXT NOT NULL,
        image_path TEXT NOT NULL CHECK (length(trim(image_path)) > 0),
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX products_category_idx ON products(category)',
    );
    await db.execute('''
      CREATE TABLE bookmarks (
        product_id INTEGER PRIMARY KEY,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening != null) {
      final db = await opening;
      await db.close();
      if (identical(_opening, opening)) {
        _opening = null;
      }
    }
  }
}
