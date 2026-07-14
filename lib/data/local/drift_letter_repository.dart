import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/letter_repository.dart';
import '../../domain/mail_sync.dart';
import '../../domain/models.dart';
import 'app_database.dart';

final class DriftLetterRepository implements LetterRepository, MailSyncStore {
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
        t.remote_thread_id,
        m.id AS message_id,
        m.parent_message_id,
        m.subject AS message_subject,
        m.body,
        m.created_at_ms AS message_created_at_ms,
        m.sync_state,
        m.rfc_message_id,
        m.remote_message_id,
        m.sync_attempts,
        m.next_sync_at_ms,
        m.last_sync_error,
        m.last_synced_at_ms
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
        remoteThreadId: first.readNullable<String>('remote_thread_id'),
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
                rfcMessageId: row.read<String>('rfc_message_id'),
                syncAttempts: row.read<int>('sync_attempts'),
                remoteMessageId: row.readNullable<String>('remote_message_id'),
                nextSyncAt: _fromNullableMs(
                  row.readNullable<int>('next_sync_at_ms'),
                ),
                lastSyncError: row.readNullable<String>('last_sync_error'),
                lastSyncAt: _fromNullableMs(
                  row.readNullable<int>('last_synced_at_ms'),
                ),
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
              rfcMessageId: Value(_rfcMessageId(messageId)),
            ),
          );
    });

    return threadId;
  }

  @override
  Future<String> reply({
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
    final messageId = _uuid.v4();
    await _database.transaction(() async {
      await _database
          .into(_database.messageRows)
          .insert(
            MessageRowsCompanion.insert(
              id: messageId,
              threadId: threadId,
              parentMessageId: Value(parentMessageId),
              subject: thread.subject,
              body: normalizedBody,
              createdAtMs: now,
              rfcMessageId: Value(_rfcMessageId(messageId)),
            ),
          );
      await (_database.update(_database.threadRows)
            ..where((row) => row.id.equals(threadId)))
          .write(ThreadRowsCompanion(updatedAtMs: Value(now)));
    });

    return messageId;
  }

  @override
  Future<String?> loadDraft({
    required String threadId,
    required String parentMessageId,
  }) async {
    final draft =
        await (_database.select(_database.draftRows)..where(
              (row) =>
                  row.threadId.equals(threadId) &
                  row.parentMessageId.equals(parentMessageId),
            ))
            .getSingleOrNull();
    return draft?.body;
  }

  @override
  Future<void> saveDraft({
    required String threadId,
    required String parentMessageId,
    required String body,
  }) async {
    if (body.isEmpty) {
      await deleteDraft(threadId: threadId, parentMessageId: parentMessageId);
      return;
    }
    await _database
        .into(_database.draftRows)
        .insertOnConflictUpdate(
          DraftRowsCompanion.insert(
            threadId: threadId,
            parentMessageId: parentMessageId,
            body: body,
            updatedAtMs: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  @override
  Future<void> deleteDraft({
    required String threadId,
    required String parentMessageId,
  }) async {
    await (_database.delete(_database.draftRows)..where(
          (row) =>
              row.threadId.equals(threadId) &
              row.parentMessageId.equals(parentMessageId),
        ))
        .go();
  }

  @override
  Future<void> enqueueLocalMessages() async {
    await (_database.update(_database.messageRows)..where(
          (row) => row.syncState.equals(MessageSyncState.localOnly.name),
        ))
        .write(
          MessageRowsCompanion(
            syncState: Value(MessageSyncState.pending.name),
            nextSyncAtMs: const Value(null),
            lastSyncError: const Value(null),
          ),
        );
  }

  @override
  Future<void> recoverInterruptedSends() async {
    await (_database.update(_database.messageRows)
          ..where((row) => row.syncState.equals(MessageSyncState.sending.name)))
        .write(
          MessageRowsCompanion(
            syncState: Value(MessageSyncState.pending.name),
            nextSyncAtMs: const Value(null),
            lastSyncError: const Value('上次发送被中断，将重新核对'),
          ),
        );
  }

  @override
  Future<OutgoingMail?> nextPendingMessage({
    required DateTime dueBefore,
  }) async {
    final rows = await _database
        .customSelect(
          '''
      SELECT
        m.id,
        m.thread_id,
        m.parent_message_id,
        m.subject,
        m.body,
        m.created_at_ms,
        m.rfc_message_id,
        m.sync_attempts,
        t.remote_thread_id,
        parent.rfc_message_id AS parent_rfc_message_id,
        parent.remote_message_id AS parent_remote_message_id,
        parent.sync_state AS parent_sync_state
      FROM message_rows m
      JOIN thread_rows t ON t.id = m.thread_id
      LEFT JOIN message_rows parent ON parent.id = m.parent_message_id
      WHERE m.sync_state = ?
        AND (m.next_sync_at_ms IS NULL OR m.next_sync_at_ms <= ?)
      ORDER BY m.created_at_ms ASC, m.id ASC
      LIMIT 100
      ''',
          variables: [
            Variable.withString(MessageSyncState.pending.name),
            Variable.withInt(dueBefore.millisecondsSinceEpoch),
          ],
          readsFrom: {_database.threadRows, _database.messageRows},
        )
        .get();

    for (final row in rows) {
      final parentId = row.readNullable<String>('parent_message_id');
      final remoteThreadId = row.readNullable<String>('remote_thread_id');
      if (parentId != null) {
        final parentIsSynced =
            row.readNullable<String>('parent_sync_state') ==
            MessageSyncState.synced.name;
        final parentHasRemoteId =
            row.readNullable<String>('parent_remote_message_id') != null;
        if (!parentIsSynced || !parentHasRemoteId || remoteThreadId == null) {
          continue;
        }
      }

      final threadId = row.read<String>('thread_id');
      final references = await _referenceChain(threadId, parentId);
      return OutgoingMail(
        localMessageId: row.read<String>('id'),
        localThreadId: threadId,
        localParentMessageId: parentId,
        subject: row.read<String>('subject'),
        body: row.read<String>('body'),
        createdAt: _fromMs(row.read<int>('created_at_ms')),
        rfcMessageId: row.read<String>('rfc_message_id'),
        inReplyTo: row.readNullable<String>('parent_rfc_message_id'),
        references: references,
        remoteThreadId: remoteThreadId,
        previousAttempts: row.read<int>('sync_attempts'),
      );
    }
    return null;
  }

  @override
  Future<int> markSending(String localMessageId, {required DateTime at}) {
    return _database.transaction(() async {
      final message = await (_database.select(
        _database.messageRows,
      )..where((row) => row.id.equals(localMessageId))).getSingle();
      if (message.syncState != MessageSyncState.pending.name) {
        throw StateError('Only pending messages can be sent.');
      }
      final attempts = message.syncAttempts + 1;
      await (_database.update(
        _database.messageRows,
      )..where((row) => row.id.equals(localMessageId))).write(
        MessageRowsCompanion(
          syncState: Value(MessageSyncState.sending.name),
          syncAttempts: Value(attempts),
          lastSyncAttemptAtMs: Value(at.millisecondsSinceEpoch),
          nextSyncAtMs: const Value(null),
          lastSyncError: const Value(null),
        ),
      );
      return attempts;
    });
  }

  @override
  Future<void> markSynced(
    String localMessageId,
    RemoteMailIdentity remote, {
    required DateTime at,
  }) {
    return _database.transaction(() async {
      final message = await (_database.select(
        _database.messageRows,
      )..where((row) => row.id.equals(localMessageId))).getSingle();
      final thread = await (_database.select(
        _database.threadRows,
      )..where((row) => row.id.equals(message.threadId))).getSingle();
      final existingThreadId = thread.remoteThreadId;
      if (existingThreadId != null && existingThreadId != remote.threadId) {
        throw StateError('Gmail returned a different thread for this message.');
      }

      await (_database.update(
        _database.messageRows,
      )..where((row) => row.id.equals(localMessageId))).write(
        MessageRowsCompanion(
          syncState: Value(MessageSyncState.synced.name),
          remoteMessageId: Value(remote.messageId),
          nextSyncAtMs: const Value(null),
          lastSyncError: const Value(null),
          lastSyncedAtMs: Value(at.millisecondsSinceEpoch),
        ),
      );
      if (existingThreadId == null) {
        await (_database.update(_database.threadRows)
              ..where((row) => row.id.equals(message.threadId)))
            .write(ThreadRowsCompanion(remoteThreadId: Value(remote.threadId)));
      }
    });
  }

  @override
  Future<void> markForRetry(
    String localMessageId, {
    required DateTime? nextAttemptAt,
    required String error,
  }) async {
    await (_database.update(
      _database.messageRows,
    )..where((row) => row.id.equals(localMessageId))).write(
      MessageRowsCompanion(
        syncState: Value(MessageSyncState.pending.name),
        nextSyncAtMs: Value(nextAttemptAt?.millisecondsSinceEpoch),
        lastSyncError: Value(error),
      ),
    );
  }

  @override
  Future<void> markFailed(
    String localMessageId, {
    required String error,
  }) async {
    await (_database.update(
      _database.messageRows,
    )..where((row) => row.id.equals(localMessageId))).write(
      MessageRowsCompanion(
        syncState: Value(MessageSyncState.failed.name),
        nextSyncAtMs: const Value(null),
        lastSyncError: Value(error),
      ),
    );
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

  static DateTime? _fromNullableMs(int? value) =>
      value == null ? null : _fromMs(value);

  static String _rfcMessageId(String localMessageId) =>
      '<$localMessageId@app.tomyself>';

  Future<List<String>> _referenceChain(
    String threadId,
    String? parentMessageId,
  ) async {
    if (parentMessageId == null) return const [];
    final messages = await (_database.select(
      _database.messageRows,
    )..where((row) => row.threadId.equals(threadId))).get();
    final byId = {for (final message in messages) message.id: message};
    final visited = <String>{};
    final references = <String>[];
    String? currentId = parentMessageId;
    while (currentId != null && visited.add(currentId)) {
      final current = byId[currentId];
      if (current == null) break;
      references.insert(0, current.rfcMessageId);
      currentId = current.parentMessageId;
    }
    return references;
  }

  static MessageSyncState _parseSyncState(String value) =>
      MessageSyncState.values.firstWhere(
        (state) => state.name == value,
        orElse: () => MessageSyncState.localOnly,
      );
}
