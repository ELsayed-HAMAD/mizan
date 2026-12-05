import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' show databaseFactory;
import 'package:sqflite_common/sqlite_api.dart';

const int schemaVersion = 2;

Future<void> _createV1Tables(Database db) async {
  await db.execute('''
    CREATE TABLE categories(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      type TEXT NOT NULL CHECK(type IN ('expense','income')),
      icon TEXT NOT NULL,
      color INTEGER NOT NULL,
      monthly_budget_cents INTEGER,
      sort_order INTEGER NOT NULL DEFAULT 0
    )
  ''');
  await db.execute('''
    CREATE TABLE transactions(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      amount_cents INTEGER NOT NULL,
      type TEXT NOT NULL CHECK(type IN ('expense','income')),
      category_id INTEGER NOT NULL REFERENCES categories(id),
      note TEXT NOT NULL DEFAULT '',
      occurred_on INTEGER NOT NULL,
      created_at INTEGER NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE settings(
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
  ''');
  await db.execute(
    'CREATE INDEX idx_transactions_occurred ON transactions(occurred_on)',
  );
}

Future<void> _createV2Tables(Database db) async {
  await db.execute('''
    CREATE TABLE recurring_rules(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      amount_cents INTEGER NOT NULL,
      type TEXT NOT NULL CHECK(type IN ('expense','income')),
      category_id INTEGER NOT NULL REFERENCES categories(id),
      note TEXT NOT NULL DEFAULT '',
      frequency TEXT NOT NULL,
      start_on INTEGER NOT NULL,
      next_due_on INTEGER NOT NULL,
      active INTEGER NOT NULL DEFAULT 1,
      created_at INTEGER NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE goals(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      target_cents INTEGER NOT NULL,
      saved_cents INTEGER NOT NULL DEFAULT 0,
      target_date INTEGER,
      created_at INTEGER NOT NULL
    )
  ''');
}

Future<Database> openAppDatabase({
  String fileName = 'mizan.db',
  DatabaseFactory? factoryOverride,
  String? pathOverride,
}) async {
  final factory = factoryOverride ?? databaseFactory;
  final path =
      pathOverride ?? p.join(await factory.getDatabasesPath(), fileName);
  return factory.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _createV1Tables(db);
        await _createV2Tables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createV2Tables(db);
        }
      },
    ),
  );
}
