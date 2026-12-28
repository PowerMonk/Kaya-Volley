import 'dart:convert';

import 'package:sqflite/sqflite.dart' as sqlite;

import '../domain/match_state.dart';
import 'match_repository.dart';

/// Stores the active match aggregate and its audit/undo history in SQLite.
/// The JSON payload is versioned independently from the SQL schema so domain
/// changes can be migrated without coupling widgets to database details.
class SqfliteMatchRepository implements MatchRepository {
  SqfliteMatchRepository({sqlite.DatabaseFactory? factory, String? path})
    : _databaseFactory = factory,
      _databasePath = path;

  static const _databaseName = 'kaya_match.db';
  static const _tableName = 'active_match';

  final sqlite.DatabaseFactory? _databaseFactory;
  final String? _databasePath;
  Future<sqlite.Database>? _databaseFuture;

  @override
  Future<MatchEngineSnapshot?> load() async {
    final database = await _database;
    final rows = await database.query(
      _tableName,
      columns: const ['payload'],
      where: 'id = ?',
      whereArgs: const [1],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final payload = jsonDecode(rows.single['payload']! as String);
    return MatchEngineSnapshot.fromJson(
      Map<String, Object?>.from(payload as Map),
    );
  }

  @override
  Future<void> save(MatchEngineSnapshot snapshot) async {
    final database = await _database;
    final payload = jsonEncode(snapshot.toJson());
    await database.transaction((transaction) async {
      await transaction.insert(_tableName, {
        'id': 1,
        'payload': payload,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqlite.ConflictAlgorithm.replace);
    });
  }

  Future<void> close() async {
    final databaseFuture = _databaseFuture;
    if (databaseFuture == null) return;
    final database = await databaseFuture;
    await database.close();
    _databaseFuture = null;
  }

  Future<sqlite.Database> get _database => _databaseFuture ??= _openDatabase();

  Future<sqlite.Database> _openDatabase() async {
    final factory = _databaseFactory ?? sqlite.databaseFactory;
    final path =
        _databasePath ?? '${await sqlite.getDatabasesPath()}/$_databaseName';
    return factory.openDatabase(
      path,
      options: sqlite.OpenDatabaseOptions(
        version: 1,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE $_tableName (
              id INTEGER PRIMARY KEY CHECK (id = 1),
              payload TEXT NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
        },
      ),
    );
  }
}
