import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/letter_repository.dart';
import '../../domain/models.dart';
import 'app_database.dart';

final class DriftLetterRepository implements LetterRepository {
  DriftLetterRepository(this._database, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final AppDatabase _database;
  final Uuid _uuid;

  @override
  Stream<List<ThreadSummary>> watchThreads() {
    final query = _database.customSelect(
      '''
      SELECT
        t.id,
        t.subject,
        t.created_at_ms,
        t.updated_at_ms,
        latest.body AS preview,
        COUNT(m.id) AS message_count
      FROM thread_rows t
      JOIN message_rows m ON m.thread_id = t.id
      JOIN message_rows latest ON latest.id = (
        SELECT lm.id
        FROM message_rows lm
        WHERE lm.thread_id = t.id
        ORDER BY lm.created_at_ms DESC, lm.id DESC
        LIMIT 1
      )
      GROUP BY t.id, t.subject, t.created_at_ms, t.updated_at_ms, latest.body
      ORDER BY t.updated_at_ms DESC
      ''',
      readsFrom: {_database.threadRows, _database.messageRows},
    );

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => ThreadSummary(
              id: row.read<String>('id'),
              subject: row.read<String>('subject'),
              preview: row.read<String>('preview'),
              createdAt: _fromMs(row.read<int>('created_at_ms')),
              updatedAt: _fromMs(row.read<int>('updated_at_ms')),
              messageCount: row.read<int>('message_count'),
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Stream<LetterThread?> watchThread(String threadId) {
    final query = _database.customSelect(
      '''
      SELECT
        t.id AS thread_id,
        t.subject AS thread_subject,
        t.created_at_ms AS thread_created_at_ms,
        t.updated_at_ms AS thread_updated_at_ms,
        m.id AS message_id,
        m.parent_message_id,
        m.subject AS message_subject,
        m.body,
        m.created_at_ms AS message_created_at_ms,
        m.sync_state,
        m.remote_message_id
      FROM thread_rows t
      JOIN message_rows m ON m.thread_id = t.id
      WHERE t.id = ?
      ORDER BY m.created_at_ms ASC, m.id ASC
      ''',
      variables: [Variable.withString(threadId)],
      readsFrom: {_database.threadRows, _database.messageRows},
    );

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final first = rows.first;
      return LetterThread(
        id: first.read<String>('thread_id'),
        subject: first.read<String>('thread_subject'),
        createdAt: _fromMs(first.read<int>('thread_created_at_ms')),
        updatedAt: _fromMs(first.read<int>('thread_updated_at_ms')),
        messages: rows
            .map(
              (row) => LetterMessage(
                id: row.read<String>('message_id'),
                threadId: row.read<String>('thread_id'),
                parentMessageId: row.readNullable<String>('parent_message_id'),
                subject: row.read<String>('message_subject'),
                body: row.read<String>('body'),
                createdAt: _fromMs(row.read<int>('message_created_at_ms')),
                syncState: _parseSyncState(row.read<String>('sync_state')),
                remoteMessageId: row.readNullable<String>('remote_message_id'),
              ),
            )
            .toList(growable: false),
      );
    });
  }

  @override
  Future<String> write({required String subject, required String body}) async {
    final normalizedBody = body.trim();
    if (normalizedBody.isEmpty) {
      throw ArgumentError.value(body, 'body', 'A letter cannot be empty.');
    }

    final threadId = _uuid.v4();
    final messageId = _uuid.v4();
    final now = DateTime.now().millisecondsSinceEpoch;
    final normalizedSubject = _subjectOrFirstLine(subject, normalizedBody);

    await _database.transaction(() async {
      await _database
          .into(_database.threadRows)
          .insert(
            ThreadRowsCompanion.insert(
              id: threadId,
              subject: normalizedSubject,
              createdAtMs: now,
              updatedAtMs: now,
            ),
          );
      await _database
          .into(_database.messageRows)
          .insert(
            MessageRowsCompanion.insert(
              id: messageId,
              threadId: threadId,
              subject: normalizedSubject,
              body: normalizedBody,
              createdAtMs: now,
            ),
          );
    });

    return threadId;
  }

  @override
  Future<void> reply({
    required String threadId,
    required String parentMessageId,
    required String body,
  }) async {
    final normalizedBody = body.trim();
    if (normalizedBody.isEmpty) {
      throw ArgumentError.value(body, 'body', 'A reply cannot be empty.');
    }

    final thread = await (_database.select(
      _database.threadRows,
    )..where((row) => row.id.equals(threadId))).getSingle();
    final parent = await (_database.select(
      _database.messageRows,
    )..where((row) => row.id.equals(parentMessageId))).getSingle();
    if (parent.threadId != threadId) {
      throw StateError('The parent message belongs to another thread.');
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    await _database.transaction(() async {
      await _database
          .into(_database.messageRows)
          .insert(
            MessageRowsCompanion.insert(
              id: _uuid.v4(),
              threadId: threadId,
              parentMessageId: Value(parentMessageId),
              subject: thread.subject,
              body: normalizedBody,
              createdAtMs: now,
            ),
          );
      await (_database.update(_database.threadRows)
            ..where((row) => row.id.equals(threadId)))
          .write(ThreadRowsCompanion(updatedAtMs: Value(now)));
    });
  }

  @override
  Future<List<MessageSearchResult>> search(String query) async {
    final match = _ftsQuery(query);
    if (match == null) return const [];

    final rows = await _database
        .customSelect(
          '''
      WITH matched_messages AS (
        SELECT message_id
        FROM message_fts
        WHERE message_fts MATCH ?

        UNION

        SELECT id AS message_id
        FROM message_rows
        WHERE subject LIKE ? ESCAPE '\\' OR body LIKE ? ESCAPE '\\'
      )
      SELECT
        t.id AS thread_id,
        t.subject AS thread_subject,
        m.id AS message_id,
        m.body,
        m.created_at_ms
      FROM matched_messages matched
      JOIN message_rows m ON m.id = matched.message_id
      JOIN thread_rows t ON t.id = m.thread_id
      ORDER BY m.created_at_ms DESC
      LIMIT 100
      ''',
          variables: [
            Variable.withString(match),
            Variable.withString(_likeQuery(query)),
            Variable.withString(_likeQuery(query)),
          ],
          readsFrom: {_database.threadRows, _database.messageRows},
        )
        .get();

    return rows
        .map(
          (row) => MessageSearchResult(
            threadId: row.read<String>('thread_id'),
            threadSubject: row.read<String>('thread_subject'),
            messageId: row.read<String>('message_id'),
            body: row.read<String>('body'),
            createdAt: _fromMs(row.read<int>('created_at_ms')),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> close() => _database.close();

  static String _subjectOrFirstLine(String subject, String body) {
    final normalized = subject.trim();
    if (normalized.isNotEmpty) return normalized;
    final firstLine = body.split('\n').first.trim();
    if (firstLine.length <= 36) return firstLine;
    return '${firstLine.substring(0, 36)}...';
  }

  static String? _ftsQuery(String query) {
    final terms = query
        .trim()
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty)
        .map((term) => term.replaceAll('"', '""'))
        .toList(growable: false);
    if (terms.isEmpty) return null;
    return terms.map((term) => '"$term"*').join(' AND ');
  }

  static String _likeQuery(String query) {
    final escaped = query
        .trim()
        .replaceAll('\\', '\\\\')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_');
    return '%$escaped%';
  }

  static DateTime _fromMs(int value) =>
      DateTime.fromMillisecondsSinceEpoch(value);

  static MessageSyncState _parseSyncState(String value) =>
      MessageSyncState.values.firstWhere(
        (state) => state.name == value,
        orElse: () => MessageSyncState.localOnly,
      );
}
