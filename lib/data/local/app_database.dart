import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class ThreadRows extends Table {
  TextColumn get id => text()();
  TextColumn get subject => text()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class MessageRows extends Table {
  TextColumn get id => text()();
  TextColumn get threadId => text().references(ThreadRows, #id)();
  TextColumn get parentMessageId => text().nullable()();
  TextColumn get subject => text()();
  TextColumn get body => text()();
  IntColumn get createdAtMs => integer()();
  TextColumn get syncState => text().withDefault(const Constant('localOnly'))();
  TextColumn get remoteMessageId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [ThreadRows, MessageRows])
final class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.defaults()
    : super(
        driftDatabase(
          name: 'tomyself',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await customStatement('''
        CREATE VIRTUAL TABLE message_fts USING fts5(
          message_id UNINDEXED,
          subject,
          body,
          tokenize = 'unicode61'
        )
      ''');
      await customStatement('''
        CREATE TRIGGER message_rows_after_insert
        AFTER INSERT ON message_rows BEGIN
          INSERT INTO message_fts(message_id, subject, body)
          VALUES (new.id, new.subject, new.body);
        END
      ''');
      await customStatement('''
        CREATE TRIGGER message_rows_after_delete
        AFTER DELETE ON message_rows BEGIN
          DELETE FROM message_fts WHERE message_id = old.id;
        END
      ''');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
