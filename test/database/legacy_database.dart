import 'package:drift/drift.dart';

part 'legacy_database.g.dart';

@DataClassName('LegacyActiveMatchRow')
class LegacyActiveMatches extends Table {
  @override
  String get tableName => 'active_match';

  IntColumn get id => integer()();
  TextColumn get payload => text()();
  TextColumn get updatedAt => text().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}

@DriftDatabase(tables: [LegacyActiveMatches])
class LegacyDatabase extends _$LegacyDatabase {
  LegacyDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (migrator) => migrator.createAll());
}
