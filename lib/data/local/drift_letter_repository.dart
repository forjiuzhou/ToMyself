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
      JOIN message_rows m ON m.thread_id = t.id AND m.deleted_at_ms IS NULL
      JOIN message_rows latest ON latest.id = (
        SELECT lm.id
        FROM message_rows lm
        WHERE lm.thread_id = t.id AND lm.deleted_at_ms IS NULL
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
        m.last_synced_at_ms,
        m.deleted_at_ms,
        m.mail_mutation_state,
        m.mail_mutation_attempts,
        m.next_mail_mutation_at_ms,
        m.last_mail_mutation_error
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
                mailMutationState: _parseMailMutationState(
                  row.read<String>('mail_mutation_state'),
                ),
                mailMutationAttempts: row.read<int>('mail_mutation_attempts'),
                remoteMessageId: row.readNullable<String>('remote_message_id'),
                nextSyncAt: _fromNullableMs(
                  row.readNullable<int>('next_sync_at_ms'),
                ),
                lastSyncError: row.readNullable<String>('last_sync_error'),
                lastSyncAt: _fromNullableMs(
                  row.readNullable<int>('last_synced_at_ms'),
                ),
                deletedAt: _fromNullableMs(
                  row.readNullable<int>('deleted_at_ms'),
                ),
                nextMailMutationAt: _fromNullableMs(
                  row.readNullable<int>('next_mail_mutation_at_ms'),
                ),
                lastMailMutationError: row.readNullable<String>(
                  'last_mail_mutation_error',
                ),
              ),
            )
            .toList(growable: false),
      );
    });
  }

  @override
  Stream<List<DeletedThreadSummary>> watchDeletedThreads() {
    final query = _database.customSelect(
      '''
      SELECT
        t.id AS thread_id,
        t.subject,
        latest.body AS preview,
        MAX(m.deleted_at_ms) AS deleted_at_ms,
        COUNT(m.id) AS message_count
      FROM thread_rows t
      JOIN message_rows m
        ON m.thread_id = t.id AND m.deleted_at_ms IS NOT NULL
      JOIN message_rows latest ON latest.id = (
        SELECT lm.id
        FROM message_rows lm
        WHERE lm.thread_id = t.id AND lm.deleted_at_ms IS NOT NULL
        ORDER BY lm.deleted_at_ms DESC, lm.created_at_ms DESC, lm.id DESC
        LIMIT 1
      )
      GROUP BY t.id, t.subject, latest.body
      ORDER BY deleted_at_ms DESC
      ''',
      readsFrom: {_database.threadRows, _database.messageRows},
    );

    return query.watch().map(
      (rows) => rows
          .map(
            (row) => DeletedThreadSummary(
              threadId: row.read<String>('thread_id'),
              subject: row.read<String>('subject'),
              preview: row.read<String>('preview'),
              deletedAt: _fromMs(row.read<int>('deleted_at_ms')),
              messageCount: row.read<int>('message_count'),
            ),
          )
          .toList(growable: false),
    );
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
  Future<void> deleteMessage(String messageId) async {
    await _database.transaction(() async {
      final message = await (_database.select(
        _database.messageRows,
      )..where((row) => row.id.equals(messageId))).getSingle();
      if (message.deletedAtMs != null) return;

      await _markDeleted(message, DateTime.now().millisecondsSinceEpoch);
      await _deleteDraftsForMessages([message.id]);
      await _refreshThreadUpdatedAt(message.threadId);
    });
  }

  @override
  Future<void> deleteThread(String threadId) async {
    await _database.transaction(() async {
      final messages = await (_database.select(
        _database.messageRows,
      )..where((row) => row.threadId.equals(threadId))).get();
      final active = messages.where((message) => message.deletedAtMs == null);
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final message in active) {
        await _markDeleted(message, now);
      }
      await _deleteDraftsForMessages(
        messages.map((message) => message.id).toList(growable: false),
      );
      await _refreshThreadUpdatedAt(threadId);
    });
  }

  @override
  Future<void> restoreMessage(String messageId) async {
    await _database.transaction(() async {
      final message = await (_database.select(
        _database.messageRows,
      )..where((row) => row.id.equals(messageId))).getSingle();
      if (message.deletedAtMs == null) return;
      await _restoreMessage(message);
      await _refreshThreadUpdatedAt(message.threadId);
    });
  }

  @override
  Future<void> restoreDeletedThread(String threadId) async {
    await _database.transaction(() async {
      final messages = await (_database.select(
        _database.messageRows,
      )..where((row) => row.threadId.equals(threadId))).get();
      for (final message in messages.where(
        (message) => message.deletedAtMs != null,
      )) {
        await _restoreMessage(message);
      }
      await _refreshThreadUpdatedAt(threadId);
    });
  }

  @override
  Future<void> purgeDeletedBefore(DateTime cutoff) async {
    await _database.transaction(() async {
      final deleted =
          await (_database.select(_database.messageRows)..where(
                (row) =>
                    row.deletedAtMs.isSmallerThanValue(
                      cutoff.millisecondsSinceEpoch,
                    ) &
                    row.mailMutationState.isIn([
                      MailMutationState.none.name,
                      MailMutationState.trashed.name,
                    ]),
              ))
              .get();
      final threadIds = deleted.map((message) => message.threadId).toSet();
      await _permanentlyDelete(deleted);
      for (final threadId in threadIds) {
        await _removeThreadIfEmpty(threadId);
        await _refreshThreadUpdatedAt(threadId);
      }
    });
  }

  @override
  Future<void> enqueueLocalMessages() async {
    await (_database.update(_database.messageRows)..where(
          (row) =>
              row.syncState.equals(MessageSyncState.localOnly.name) &
              row.deletedAtMs.isNull(),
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
  Future<void> recoverInterruptedMailMutations() async {
    await (_database.update(_database.messageRows)..where(
          (row) =>
              row.mailMutationState.equals(MailMutationState.trashing.name),
        ))
        .write(
          MessageRowsCompanion(
            mailMutationState: Value(MailMutationState.pendingTrash.name),
            nextMailMutationAtMs: const Value(null),
            lastMailMutationError: const Value('上次移入垃圾箱被中断，将重新核对'),
          ),
        );
    await (_database.update(_database.messageRows)..where(
          (row) =>
              row.mailMutationState.equals(MailMutationState.restoring.name),
        ))
        .write(
          MessageRowsCompanion(
            mailMutationState: Value(MailMutationState.pendingRestore.name),
            nextMailMutationAtMs: const Value(null),
            lastMailMutationError: const Value('上次恢复被中断，将重新核对'),
          ),
        );
  }

  @override
  Future<PendingMailMutation?> nextPendingMailMutation({
    required DateTime dueBefore,
  }) async {
    final row =
        await (_database.select(_database.messageRows)
              ..where(
                (row) =>
                    row.mailMutationState.isIn([
                      MailMutationState.pendingTrash.name,
                      MailMutationState.pendingRestore.name,
                    ]) &
                    (row.nextMailMutationAtMs.isNull() |
                        row.nextMailMutationAtMs.isSmallerOrEqualValue(
                          dueBefore.millisecondsSinceEpoch,
                        )),
              )
              ..orderBy([
                (row) => OrderingTerm.asc(row.createdAtMs),
                (row) => OrderingTerm.asc(row.id),
              ])
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    return PendingMailMutation(
      localMessageId: row.id,
      kind: row.mailMutationState == MailMutationState.pendingTrash.name
          ? MailMutationKind.trash
          : MailMutationKind.restore,
      rfcMessageId: row.rfcMessageId,
      previousAttempts: row.mailMutationAttempts,
      remoteMessageId: row.remoteMessageId,
    );
  }

  @override
  Future<int> markMailMutationRunning(
    String localMessageId, {
    required MailMutationKind kind,
  }) {
    return _database.transaction(() async {
      final message = await (_database.select(
        _database.messageRows,
      )..where((row) => row.id.equals(localMessageId))).getSingle();
      final expected = kind == MailMutationKind.trash
          ? MailMutationState.pendingTrash.name
          : MailMutationState.pendingRestore.name;
      if (message.mailMutationState != expected) {
        throw StateError('The mail mutation is no longer pending.');
      }
      final attempts = message.mailMutationAttempts + 1;
      await (_database.update(
        _database.messageRows,
      )..where((row) => row.id.equals(localMessageId))).write(
        MessageRowsCompanion(
          mailMutationState: Value(
            kind == MailMutationKind.trash
                ? MailMutationState.trashing.name
                : MailMutationState.restoring.name,
          ),
          mailMutationAttempts: Value(attempts),
          nextMailMutationAtMs: const Value(null),
          lastMailMutationError: const Value(null),
        ),
      );
      return attempts;
    });
  }

  @override
  Future<void> markMailMutationSynced(
    String localMessageId, {
    required MailMutationKind kind,
    String? remoteMessageId,
  }) async {
    await (_database.update(
      _database.messageRows,
    )..where((row) => row.id.equals(localMessageId))).write(
      MessageRowsCompanion(
        remoteMessageId: remoteMessageId == null
            ? const Value.absent()
            : Value(remoteMessageId),
        mailMutationState: Value(
          kind == MailMutationKind.trash
              ? MailMutationState.trashed.name
              : MailMutationState.none.name,
        ),
        nextMailMutationAtMs: const Value(null),
        lastMailMutationError: const Value(null),
      ),
    );
  }

  @override
  Future<void> markMailMutationForRetry(
    String localMessageId, {
    required MailMutationKind kind,
    required DateTime? nextAttemptAt,
    required String error,
  }) async {
    await (_database.update(
      _database.messageRows,
    )..where((row) => row.id.equals(localMessageId))).write(
      MessageRowsCompanion(
        mailMutationState: Value(
          kind == MailMutationKind.trash
              ? MailMutationState.pendingTrash.name
              : MailMutationState.pendingRestore.name,
        ),
        nextMailMutationAtMs: Value(nextAttemptAt?.millisecondsSinceEpoch),
        lastMailMutationError: Value(error),
      ),
    );
  }

  @override
  Future<void> markMailMutationFailed(
    String localMessageId, {
    required MailMutationKind kind,
    required String error,
  }) async {
    await (_database.update(
      _database.messageRows,
    )..where((row) => row.id.equals(localMessageId))).write(
      MessageRowsCompanion(
        mailMutationState: Value(
          kind == MailMutationKind.trash
              ? MailMutationState.trashFailed.name
              : MailMutationState.restoreFailed.name,
        ),
        nextMailMutationAtMs: const Value(null),
        lastMailMutationError: Value(error),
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
        AND m.deleted_at_ms IS NULL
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
        WHERE deleted_at_ms IS NULL
          AND (subject LIKE ? ESCAPE '\\' OR body LIKE ? ESCAPE '\\')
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
      WHERE m.deleted_at_ms IS NULL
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

  static MailMutationState _parseMailMutationState(String value) =>
      MailMutationState.values.firstWhere(
        (state) => state.name == value,
        orElse: () => MailMutationState.none,
      );

  Future<void> _markDeleted(MessageRow message, int deletedAtMs) async {
    final nextMutation = _mutationAfterDelete(message);
    await (_database.update(
      _database.messageRows,
    )..where((row) => row.id.equals(message.id))).write(
      MessageRowsCompanion(
        deletedAtMs: Value(deletedAtMs),
        mailMutationState: Value(nextMutation.name),
        nextMailMutationAtMs: const Value(null),
        lastMailMutationError: const Value(null),
      ),
    );
  }

  Future<void> _restoreMessage(MessageRow message) async {
    final nextMutation = _mutationAfterRestore(message);
    await (_database.update(
      _database.messageRows,
    )..where((row) => row.id.equals(message.id))).write(
      MessageRowsCompanion(
        deletedAtMs: const Value(null),
        mailMutationState: Value(nextMutation.name),
        nextMailMutationAtMs: const Value(null),
        lastMailMutationError: const Value(null),
      ),
    );
  }

  static MailMutationState _mutationAfterDelete(MessageRow message) {
    switch (_parseMailMutationState(message.mailMutationState)) {
      case MailMutationState.trashed:
      case MailMutationState.pendingTrash:
      case MailMutationState.trashing:
        return message.remoteMessageId == null
            ? MailMutationState.none
            : MailMutationState.trashed;
      case MailMutationState.pendingRestore:
      case MailMutationState.restoring:
      case MailMutationState.restoreFailed:
        return MailMutationState.pendingTrash;
      case MailMutationState.none:
      case MailMutationState.trashFailed:
        final mayExistRemotely =
            message.remoteMessageId != null ||
            message.syncState == MessageSyncState.sending.name ||
            message.syncState == MessageSyncState.synced.name;
        return mayExistRemotely
            ? MailMutationState.pendingTrash
            : MailMutationState.none;
    }
  }

  static MailMutationState _mutationAfterRestore(MessageRow message) {
    switch (_parseMailMutationState(message.mailMutationState)) {
      case MailMutationState.trashed:
      case MailMutationState.trashing:
      case MailMutationState.trashFailed:
        return message.remoteMessageId == null
            ? MailMutationState.none
            : MailMutationState.pendingRestore;
      case MailMutationState.pendingTrash:
      case MailMutationState.none:
        return MailMutationState.none;
      case MailMutationState.pendingRestore:
      case MailMutationState.restoring:
      case MailMutationState.restoreFailed:
        return MailMutationState.pendingRestore;
    }
  }

  Future<void> _deleteDraftsForMessages(List<String> messageIds) async {
    if (messageIds.isEmpty) return;
    await (_database.delete(
      _database.draftRows,
    )..where((row) => row.parentMessageId.isIn(messageIds))).go();
  }

  Future<void> _refreshThreadUpdatedAt(String threadId) async {
    final thread = await (_database.select(
      _database.threadRows,
    )..where((row) => row.id.equals(threadId))).getSingleOrNull();
    if (thread == null) return;
    final latest =
        await (_database.selectOnly(_database.messageRows)
              ..addColumns([_database.messageRows.createdAtMs.max()])
              ..where(
                _database.messageRows.threadId.equals(threadId) &
                    _database.messageRows.deletedAtMs.isNull(),
              ))
            .getSingle();
    final updatedAt = latest.read(_database.messageRows.createdAtMs.max());
    if (updatedAt == null) return;
    await (_database.update(_database.threadRows)
          ..where((row) => row.id.equals(threadId)))
        .write(ThreadRowsCompanion(updatedAtMs: Value(updatedAt)));
  }

  Future<void> _permanentlyDelete(List<MessageRow> messages) async {
    if (messages.isEmpty) return;
    await _deleteDraftsForMessages(
      messages.map((message) => message.id).toList(growable: false),
    );
    for (final message in messages) {
      await (_database.update(
        _database.messageRows,
      )..where((row) => row.parentMessageId.equals(message.id))).write(
        MessageRowsCompanion(parentMessageId: Value(message.parentMessageId)),
      );
      await (_database.delete(
        _database.messageRows,
      )..where((row) => row.id.equals(message.id))).go();
    }
  }

  Future<void> _removeThreadIfEmpty(String threadId) async {
    final count =
        await (_database.select(_database.messageRows)
              ..where((row) => row.threadId.equals(threadId)))
            .get()
            .then((messages) => messages.length);
    if (count != 0) return;
    await (_database.delete(
      _database.threadRows,
    )..where((row) => row.id.equals(threadId))).go();
  }
}
