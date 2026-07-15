import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class ThreadRows extends Table {
  TextColumn get id => text()();
  TextColumn get subject => text()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();
  TextColumn get remoteThreadId => text().nullable()();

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
  TextColumn get rfcMessageId => text().withDefault(const Constant(''))();
  TextColumn get remoteMessageId => text().nullable()();
  IntColumn get syncAttempts => integer().withDefault(const Constant(0))();
  IntColumn get nextSyncAtMs => integer().nullable()();
  TextColumn get lastSyncError => text().nullable()();
  IntColumn get lastSyncAttemptAtMs => integer().nullable()();
  IntColumn get lastSyncedAtMs => integer().nullable()();
  IntColumn get deletedAtMs => integer().nullable()();
  TextColumn get mailMutationState =>
      text().withDefault(const Constant('none'))();
  IntColumn get mailMutationAttempts =>
      integer().withDefault(const Constant(0))();
  IntColumn get nextMailMutationAtMs => integer().nullable()();
  TextColumn get lastMailMutationError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SyncMetadataRows extends Table {
  TextColumn get accountKey => text()();
  TextColumn get accountEmail => text().nullable()();
  TextColumn get remoteLabelId => text().nullable()();
  TextColumn get historyId => text().nullable()();
  IntColumn get lastFullSyncAtMs => integer().nullable()();
  IntColumn get lastIncrementalSyncAtMs => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {accountKey};
}

class DraftRows extends Table {
  TextColumn get threadId => text().references(ThreadRows, #id)();
  TextColumn get parentMessageId => text().references(MessageRows, #id)();
  TextColumn get body => text()();
  IntColumn get updatedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {threadId, parentMessageId};
}

@DriftDatabase(tables: [ThreadRows, MessageRows, SyncMetadataRows, DraftRows])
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
  int get schemaVersion => 4;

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
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(threadRows, threadRows.remoteThreadId);
        await migrator.addColumn(messageRows, messageRows.rfcMessageId);
        await migrator.addColumn(messageRows, messageRows.syncAttempts);
        await migrator.addColumn(messageRows, messageRows.nextSyncAtMs);
        await migrator.addColumn(messageRows, messageRows.lastSyncError);
        await migrator.addColumn(messageRows, messageRows.lastSyncAttemptAtMs);
        await migrator.addColumn(messageRows, messageRows.lastSyncedAtMs);
        await migrator.createTable(syncMetadataRows);
        await customStatement('''
          UPDATE message_rows
          SET rfc_message_id = '<' || id || '@app.tomyself>'
          WHERE rfc_message_id = ''
        ''');
      }
      if (from < 3) {
        await migrator.createTable(draftRows);
      }
      if (from < 4) {
        await migrator.addColumn(messageRows, messageRows.deletedAtMs);
        await migrator.addColumn(messageRows, messageRows.mailMutationState);
        await migrator.addColumn(messageRows, messageRows.mailMutationAttempts);
        await migrator.addColumn(messageRows, messageRows.nextMailMutationAtMs);
        await migrator.addColumn(
          messageRows,
          messageRows.lastMailMutationError,
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
