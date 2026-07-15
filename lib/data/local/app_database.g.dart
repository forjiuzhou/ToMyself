// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ThreadRowsTable extends ThreadRows
    with TableInfo<$ThreadRowsTable, ThreadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThreadRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteThreadIdMeta = const VerificationMeta(
    'remoteThreadId',
  );
  @override
  late final GeneratedColumn<String> remoteThreadId = GeneratedColumn<String>(
    'remote_thread_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subject,
    createdAtMs,
    updatedAtMs,
    remoteThreadId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'thread_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ThreadRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    if (data.containsKey('remote_thread_id')) {
      context.handle(
        _remoteThreadIdMeta,
        remoteThreadId.isAcceptableOrUnknown(
          data['remote_thread_id']!,
          _remoteThreadIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ThreadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThreadRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
      remoteThreadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_thread_id'],
      ),
    );
  }

  @override
  $ThreadRowsTable createAlias(String alias) {
    return $ThreadRowsTable(attachedDatabase, alias);
  }
}

class ThreadRow extends DataClass implements Insertable<ThreadRow> {
  final String id;
  final String subject;
  final int createdAtMs;
  final int updatedAtMs;
  final String? remoteThreadId;
  const ThreadRow({
    required this.id,
    required this.subject,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.remoteThreadId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject'] = Variable<String>(subject);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    if (!nullToAbsent || remoteThreadId != null) {
      map['remote_thread_id'] = Variable<String>(remoteThreadId);
    }
    return map;
  }

  ThreadRowsCompanion toCompanion(bool nullToAbsent) {
    return ThreadRowsCompanion(
      id: Value(id),
      subject: Value(subject),
      createdAtMs: Value(createdAtMs),
      updatedAtMs: Value(updatedAtMs),
      remoteThreadId: remoteThreadId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteThreadId),
    );
  }

  factory ThreadRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ThreadRow(
      id: serializer.fromJson<String>(json['id']),
      subject: serializer.fromJson<String>(json['subject']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
      remoteThreadId: serializer.fromJson<String?>(json['remoteThreadId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subject': serializer.toJson<String>(subject),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
      'remoteThreadId': serializer.toJson<String?>(remoteThreadId),
    };
  }

  ThreadRow copyWith({
    String? id,
    String? subject,
    int? createdAtMs,
    int? updatedAtMs,
    Value<String?> remoteThreadId = const Value.absent(),
  }) => ThreadRow(
    id: id ?? this.id,
    subject: subject ?? this.subject,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
    remoteThreadId: remoteThreadId.present
        ? remoteThreadId.value
        : this.remoteThreadId,
  );
  ThreadRow copyWithCompanion(ThreadRowsCompanion data) {
    return ThreadRow(
      id: data.id.present ? data.id.value : this.id,
      subject: data.subject.present ? data.subject.value : this.subject,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
      remoteThreadId: data.remoteThreadId.present
          ? data.remoteThreadId.value
          : this.remoteThreadId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ThreadRow(')
          ..write('id: $id, ')
          ..write('subject: $subject, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('remoteThreadId: $remoteThreadId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, subject, createdAtMs, updatedAtMs, remoteThreadId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ThreadRow &&
          other.id == this.id &&
          other.subject == this.subject &&
          other.createdAtMs == this.createdAtMs &&
          other.updatedAtMs == this.updatedAtMs &&
          other.remoteThreadId == this.remoteThreadId);
}

class ThreadRowsCompanion extends UpdateCompanion<ThreadRow> {
  final Value<String> id;
  final Value<String> subject;
  final Value<int> createdAtMs;
  final Value<int> updatedAtMs;
  final Value<String?> remoteThreadId;
  final Value<int> rowid;
  const ThreadRowsCompanion({
    this.id = const Value.absent(),
    this.subject = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.remoteThreadId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ThreadRowsCompanion.insert({
    required String id,
    required String subject,
    required int createdAtMs,
    required int updatedAtMs,
    this.remoteThreadId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subject = Value(subject),
       createdAtMs = Value(createdAtMs),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<ThreadRow> custom({
    Expression<String>? id,
    Expression<String>? subject,
    Expression<int>? createdAtMs,
    Expression<int>? updatedAtMs,
    Expression<String>? remoteThreadId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subject != null) 'subject': subject,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (remoteThreadId != null) 'remote_thread_id': remoteThreadId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ThreadRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? subject,
    Value<int>? createdAtMs,
    Value<int>? updatedAtMs,
    Value<String?>? remoteThreadId,
    Value<int>? rowid,
  }) {
    return ThreadRowsCompanion(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      remoteThreadId: remoteThreadId ?? this.remoteThreadId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (remoteThreadId.present) {
      map['remote_thread_id'] = Variable<String>(remoteThreadId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThreadRowsCompanion(')
          ..write('id: $id, ')
          ..write('subject: $subject, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('remoteThreadId: $remoteThreadId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessageRowsTable extends MessageRows
    with TableInfo<$MessageRowsTable, MessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessageRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<String> threadId = GeneratedColumn<String>(
    'thread_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES thread_rows (id)',
    ),
  );
  static const VerificationMeta _parentMessageIdMeta = const VerificationMeta(
    'parentMessageId',
  );
  @override
  late final GeneratedColumn<String> parentMessageId = GeneratedColumn<String>(
    'parent_message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('localOnly'),
  );
  static const VerificationMeta _rfcMessageIdMeta = const VerificationMeta(
    'rfcMessageId',
  );
  @override
  late final GeneratedColumn<String> rfcMessageId = GeneratedColumn<String>(
    'rfc_message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _remoteMessageIdMeta = const VerificationMeta(
    'remoteMessageId',
  );
  @override
  late final GeneratedColumn<String> remoteMessageId = GeneratedColumn<String>(
    'remote_message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncAttemptsMeta = const VerificationMeta(
    'syncAttempts',
  );
  @override
  late final GeneratedColumn<int> syncAttempts = GeneratedColumn<int>(
    'sync_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextSyncAtMsMeta = const VerificationMeta(
    'nextSyncAtMs',
  );
  @override
  late final GeneratedColumn<int> nextSyncAtMs = GeneratedColumn<int>(
    'next_sync_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncErrorMeta = const VerificationMeta(
    'lastSyncError',
  );
  @override
  late final GeneratedColumn<String> lastSyncError = GeneratedColumn<String>(
    'last_sync_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncAttemptAtMsMeta =
      const VerificationMeta('lastSyncAttemptAtMs');
  @override
  late final GeneratedColumn<int> lastSyncAttemptAtMs = GeneratedColumn<int>(
    'last_sync_attempt_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedAtMsMeta = const VerificationMeta(
    'lastSyncedAtMs',
  );
  @override
  late final GeneratedColumn<int> lastSyncedAtMs = GeneratedColumn<int>(
    'last_synced_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMsMeta = const VerificationMeta(
    'deletedAtMs',
  );
  @override
  late final GeneratedColumn<int> deletedAtMs = GeneratedColumn<int>(
    'deleted_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mailMutationStateMeta = const VerificationMeta(
    'mailMutationState',
  );
  @override
  late final GeneratedColumn<String> mailMutationState =
      GeneratedColumn<String>(
        'mail_mutation_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('none'),
      );
  static const VerificationMeta _mailMutationAttemptsMeta =
      const VerificationMeta('mailMutationAttempts');
  @override
  late final GeneratedColumn<int> mailMutationAttempts = GeneratedColumn<int>(
    'mail_mutation_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextMailMutationAtMsMeta =
      const VerificationMeta('nextMailMutationAtMs');
  @override
  late final GeneratedColumn<int> nextMailMutationAtMs = GeneratedColumn<int>(
    'next_mail_mutation_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastMailMutationErrorMeta =
      const VerificationMeta('lastMailMutationError');
  @override
  late final GeneratedColumn<String> lastMailMutationError =
      GeneratedColumn<String>(
        'last_mail_mutation_error',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    threadId,
    parentMessageId,
    subject,
    body,
    createdAtMs,
    syncState,
    rfcMessageId,
    remoteMessageId,
    syncAttempts,
    nextSyncAtMs,
    lastSyncError,
    lastSyncAttemptAtMs,
    lastSyncedAtMs,
    deletedAtMs,
    mailMutationState,
    mailMutationAttempts,
    nextMailMutationAtMs,
    lastMailMutationError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'message_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_threadIdMeta);
    }
    if (data.containsKey('parent_message_id')) {
      context.handle(
        _parentMessageIdMeta,
        parentMessageId.isAcceptableOrUnknown(
          data['parent_message_id']!,
          _parentMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    if (data.containsKey('rfc_message_id')) {
      context.handle(
        _rfcMessageIdMeta,
        rfcMessageId.isAcceptableOrUnknown(
          data['rfc_message_id']!,
          _rfcMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('remote_message_id')) {
      context.handle(
        _remoteMessageIdMeta,
        remoteMessageId.isAcceptableOrUnknown(
          data['remote_message_id']!,
          _remoteMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('sync_attempts')) {
      context.handle(
        _syncAttemptsMeta,
        syncAttempts.isAcceptableOrUnknown(
          data['sync_attempts']!,
          _syncAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('next_sync_at_ms')) {
      context.handle(
        _nextSyncAtMsMeta,
        nextSyncAtMs.isAcceptableOrUnknown(
          data['next_sync_at_ms']!,
          _nextSyncAtMsMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_error')) {
      context.handle(
        _lastSyncErrorMeta,
        lastSyncError.isAcceptableOrUnknown(
          data['last_sync_error']!,
          _lastSyncErrorMeta,
        ),
      );
    }
    if (data.containsKey('last_sync_attempt_at_ms')) {
      context.handle(
        _lastSyncAttemptAtMsMeta,
        lastSyncAttemptAtMs.isAcceptableOrUnknown(
          data['last_sync_attempt_at_ms']!,
          _lastSyncAttemptAtMsMeta,
        ),
      );
    }
    if (data.containsKey('last_synced_at_ms')) {
      context.handle(
        _lastSyncedAtMsMeta,
        lastSyncedAtMs.isAcceptableOrUnknown(
          data['last_synced_at_ms']!,
          _lastSyncedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at_ms')) {
      context.handle(
        _deletedAtMsMeta,
        deletedAtMs.isAcceptableOrUnknown(
          data['deleted_at_ms']!,
          _deletedAtMsMeta,
        ),
      );
    }
    if (data.containsKey('mail_mutation_state')) {
      context.handle(
        _mailMutationStateMeta,
        mailMutationState.isAcceptableOrUnknown(
          data['mail_mutation_state']!,
          _mailMutationStateMeta,
        ),
      );
    }
    if (data.containsKey('mail_mutation_attempts')) {
      context.handle(
        _mailMutationAttemptsMeta,
        mailMutationAttempts.isAcceptableOrUnknown(
          data['mail_mutation_attempts']!,
          _mailMutationAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('next_mail_mutation_at_ms')) {
      context.handle(
        _nextMailMutationAtMsMeta,
        nextMailMutationAtMs.isAcceptableOrUnknown(
          data['next_mail_mutation_at_ms']!,
          _nextMailMutationAtMsMeta,
        ),
      );
    }
    if (data.containsKey('last_mail_mutation_error')) {
      context.handle(
        _lastMailMutationErrorMeta,
        lastMailMutationError.isAcceptableOrUnknown(
          data['last_mail_mutation_error']!,
          _lastMailMutationErrorMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thread_id'],
      )!,
      parentMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_message_id'],
      ),
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
      rfcMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rfc_message_id'],
      )!,
      remoteMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_message_id'],
      ),
      syncAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_attempts'],
      )!,
      nextSyncAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_sync_at_ms'],
      ),
      lastSyncError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_sync_error'],
      ),
      lastSyncAttemptAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sync_attempt_at_ms'],
      ),
      lastSyncedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_synced_at_ms'],
      ),
      deletedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at_ms'],
      ),
      mailMutationState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mail_mutation_state'],
      )!,
      mailMutationAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mail_mutation_attempts'],
      )!,
      nextMailMutationAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_mail_mutation_at_ms'],
      ),
      lastMailMutationError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_mail_mutation_error'],
      ),
    );
  }

  @override
  $MessageRowsTable createAlias(String alias) {
    return $MessageRowsTable(attachedDatabase, alias);
  }
}

class MessageRow extends DataClass implements Insertable<MessageRow> {
  final String id;
  final String threadId;
  final String? parentMessageId;
  final String subject;
  final String body;
  final int createdAtMs;
  final String syncState;
  final String rfcMessageId;
  final String? remoteMessageId;
  final int syncAttempts;
  final int? nextSyncAtMs;
  final String? lastSyncError;
  final int? lastSyncAttemptAtMs;
  final int? lastSyncedAtMs;
  final int? deletedAtMs;
  final String mailMutationState;
  final int mailMutationAttempts;
  final int? nextMailMutationAtMs;
  final String? lastMailMutationError;
  const MessageRow({
    required this.id,
    required this.threadId,
    this.parentMessageId,
    required this.subject,
    required this.body,
    required this.createdAtMs,
    required this.syncState,
    required this.rfcMessageId,
    this.remoteMessageId,
    required this.syncAttempts,
    this.nextSyncAtMs,
    this.lastSyncError,
    this.lastSyncAttemptAtMs,
    this.lastSyncedAtMs,
    this.deletedAtMs,
    required this.mailMutationState,
    required this.mailMutationAttempts,
    this.nextMailMutationAtMs,
    this.lastMailMutationError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['thread_id'] = Variable<String>(threadId);
    if (!nullToAbsent || parentMessageId != null) {
      map['parent_message_id'] = Variable<String>(parentMessageId);
    }
    map['subject'] = Variable<String>(subject);
    map['body'] = Variable<String>(body);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['sync_state'] = Variable<String>(syncState);
    map['rfc_message_id'] = Variable<String>(rfcMessageId);
    if (!nullToAbsent || remoteMessageId != null) {
      map['remote_message_id'] = Variable<String>(remoteMessageId);
    }
    map['sync_attempts'] = Variable<int>(syncAttempts);
    if (!nullToAbsent || nextSyncAtMs != null) {
      map['next_sync_at_ms'] = Variable<int>(nextSyncAtMs);
    }
    if (!nullToAbsent || lastSyncError != null) {
      map['last_sync_error'] = Variable<String>(lastSyncError);
    }
    if (!nullToAbsent || lastSyncAttemptAtMs != null) {
      map['last_sync_attempt_at_ms'] = Variable<int>(lastSyncAttemptAtMs);
    }
    if (!nullToAbsent || lastSyncedAtMs != null) {
      map['last_synced_at_ms'] = Variable<int>(lastSyncedAtMs);
    }
    if (!nullToAbsent || deletedAtMs != null) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs);
    }
    map['mail_mutation_state'] = Variable<String>(mailMutationState);
    map['mail_mutation_attempts'] = Variable<int>(mailMutationAttempts);
    if (!nullToAbsent || nextMailMutationAtMs != null) {
      map['next_mail_mutation_at_ms'] = Variable<int>(nextMailMutationAtMs);
    }
    if (!nullToAbsent || lastMailMutationError != null) {
      map['last_mail_mutation_error'] = Variable<String>(lastMailMutationError);
    }
    return map;
  }

  MessageRowsCompanion toCompanion(bool nullToAbsent) {
    return MessageRowsCompanion(
      id: Value(id),
      threadId: Value(threadId),
      parentMessageId: parentMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentMessageId),
      subject: Value(subject),
      body: Value(body),
      createdAtMs: Value(createdAtMs),
      syncState: Value(syncState),
      rfcMessageId: Value(rfcMessageId),
      remoteMessageId: remoteMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteMessageId),
      syncAttempts: Value(syncAttempts),
      nextSyncAtMs: nextSyncAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(nextSyncAtMs),
      lastSyncError: lastSyncError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncError),
      lastSyncAttemptAtMs: lastSyncAttemptAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAttemptAtMs),
      lastSyncedAtMs: lastSyncedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAtMs),
      deletedAtMs: deletedAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAtMs),
      mailMutationState: Value(mailMutationState),
      mailMutationAttempts: Value(mailMutationAttempts),
      nextMailMutationAtMs: nextMailMutationAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(nextMailMutationAtMs),
      lastMailMutationError: lastMailMutationError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMailMutationError),
    );
  }

  factory MessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageRow(
      id: serializer.fromJson<String>(json['id']),
      threadId: serializer.fromJson<String>(json['threadId']),
      parentMessageId: serializer.fromJson<String?>(json['parentMessageId']),
      subject: serializer.fromJson<String>(json['subject']),
      body: serializer.fromJson<String>(json['body']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      syncState: serializer.fromJson<String>(json['syncState']),
      rfcMessageId: serializer.fromJson<String>(json['rfcMessageId']),
      remoteMessageId: serializer.fromJson<String?>(json['remoteMessageId']),
      syncAttempts: serializer.fromJson<int>(json['syncAttempts']),
      nextSyncAtMs: serializer.fromJson<int?>(json['nextSyncAtMs']),
      lastSyncError: serializer.fromJson<String?>(json['lastSyncError']),
      lastSyncAttemptAtMs: serializer.fromJson<int?>(
        json['lastSyncAttemptAtMs'],
      ),
      lastSyncedAtMs: serializer.fromJson<int?>(json['lastSyncedAtMs']),
      deletedAtMs: serializer.fromJson<int?>(json['deletedAtMs']),
      mailMutationState: serializer.fromJson<String>(json['mailMutationState']),
      mailMutationAttempts: serializer.fromJson<int>(
        json['mailMutationAttempts'],
      ),
      nextMailMutationAtMs: serializer.fromJson<int?>(
        json['nextMailMutationAtMs'],
      ),
      lastMailMutationError: serializer.fromJson<String?>(
        json['lastMailMutationError'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'threadId': serializer.toJson<String>(threadId),
      'parentMessageId': serializer.toJson<String?>(parentMessageId),
      'subject': serializer.toJson<String>(subject),
      'body': serializer.toJson<String>(body),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'syncState': serializer.toJson<String>(syncState),
      'rfcMessageId': serializer.toJson<String>(rfcMessageId),
      'remoteMessageId': serializer.toJson<String?>(remoteMessageId),
      'syncAttempts': serializer.toJson<int>(syncAttempts),
      'nextSyncAtMs': serializer.toJson<int?>(nextSyncAtMs),
      'lastSyncError': serializer.toJson<String?>(lastSyncError),
      'lastSyncAttemptAtMs': serializer.toJson<int?>(lastSyncAttemptAtMs),
      'lastSyncedAtMs': serializer.toJson<int?>(lastSyncedAtMs),
      'deletedAtMs': serializer.toJson<int?>(deletedAtMs),
      'mailMutationState': serializer.toJson<String>(mailMutationState),
      'mailMutationAttempts': serializer.toJson<int>(mailMutationAttempts),
      'nextMailMutationAtMs': serializer.toJson<int?>(nextMailMutationAtMs),
      'lastMailMutationError': serializer.toJson<String?>(
        lastMailMutationError,
      ),
    };
  }

  MessageRow copyWith({
    String? id,
    String? threadId,
    Value<String?> parentMessageId = const Value.absent(),
    String? subject,
    String? body,
    int? createdAtMs,
    String? syncState,
    String? rfcMessageId,
    Value<String?> remoteMessageId = const Value.absent(),
    int? syncAttempts,
    Value<int?> nextSyncAtMs = const Value.absent(),
    Value<String?> lastSyncError = const Value.absent(),
    Value<int?> lastSyncAttemptAtMs = const Value.absent(),
    Value<int?> lastSyncedAtMs = const Value.absent(),
    Value<int?> deletedAtMs = const Value.absent(),
    String? mailMutationState,
    int? mailMutationAttempts,
    Value<int?> nextMailMutationAtMs = const Value.absent(),
    Value<String?> lastMailMutationError = const Value.absent(),
  }) => MessageRow(
    id: id ?? this.id,
    threadId: threadId ?? this.threadId,
    parentMessageId: parentMessageId.present
        ? parentMessageId.value
        : this.parentMessageId,
    subject: subject ?? this.subject,
    body: body ?? this.body,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    syncState: syncState ?? this.syncState,
    rfcMessageId: rfcMessageId ?? this.rfcMessageId,
    remoteMessageId: remoteMessageId.present
        ? remoteMessageId.value
        : this.remoteMessageId,
    syncAttempts: syncAttempts ?? this.syncAttempts,
    nextSyncAtMs: nextSyncAtMs.present ? nextSyncAtMs.value : this.nextSyncAtMs,
    lastSyncError: lastSyncError.present
        ? lastSyncError.value
        : this.lastSyncError,
    lastSyncAttemptAtMs: lastSyncAttemptAtMs.present
        ? lastSyncAttemptAtMs.value
        : this.lastSyncAttemptAtMs,
    lastSyncedAtMs: lastSyncedAtMs.present
        ? lastSyncedAtMs.value
        : this.lastSyncedAtMs,
    deletedAtMs: deletedAtMs.present ? deletedAtMs.value : this.deletedAtMs,
    mailMutationState: mailMutationState ?? this.mailMutationState,
    mailMutationAttempts: mailMutationAttempts ?? this.mailMutationAttempts,
    nextMailMutationAtMs: nextMailMutationAtMs.present
        ? nextMailMutationAtMs.value
        : this.nextMailMutationAtMs,
    lastMailMutationError: lastMailMutationError.present
        ? lastMailMutationError.value
        : this.lastMailMutationError,
  );
  MessageRow copyWithCompanion(MessageRowsCompanion data) {
    return MessageRow(
      id: data.id.present ? data.id.value : this.id,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      parentMessageId: data.parentMessageId.present
          ? data.parentMessageId.value
          : this.parentMessageId,
      subject: data.subject.present ? data.subject.value : this.subject,
      body: data.body.present ? data.body.value : this.body,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      rfcMessageId: data.rfcMessageId.present
          ? data.rfcMessageId.value
          : this.rfcMessageId,
      remoteMessageId: data.remoteMessageId.present
          ? data.remoteMessageId.value
          : this.remoteMessageId,
      syncAttempts: data.syncAttempts.present
          ? data.syncAttempts.value
          : this.syncAttempts,
      nextSyncAtMs: data.nextSyncAtMs.present
          ? data.nextSyncAtMs.value
          : this.nextSyncAtMs,
      lastSyncError: data.lastSyncError.present
          ? data.lastSyncError.value
          : this.lastSyncError,
      lastSyncAttemptAtMs: data.lastSyncAttemptAtMs.present
          ? data.lastSyncAttemptAtMs.value
          : this.lastSyncAttemptAtMs,
      lastSyncedAtMs: data.lastSyncedAtMs.present
          ? data.lastSyncedAtMs.value
          : this.lastSyncedAtMs,
      deletedAtMs: data.deletedAtMs.present
          ? data.deletedAtMs.value
          : this.deletedAtMs,
      mailMutationState: data.mailMutationState.present
          ? data.mailMutationState.value
          : this.mailMutationState,
      mailMutationAttempts: data.mailMutationAttempts.present
          ? data.mailMutationAttempts.value
          : this.mailMutationAttempts,
      nextMailMutationAtMs: data.nextMailMutationAtMs.present
          ? data.nextMailMutationAtMs.value
          : this.nextMailMutationAtMs,
      lastMailMutationError: data.lastMailMutationError.present
          ? data.lastMailMutationError.value
          : this.lastMailMutationError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageRow(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('parentMessageId: $parentMessageId, ')
          ..write('subject: $subject, ')
          ..write('body: $body, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('syncState: $syncState, ')
          ..write('rfcMessageId: $rfcMessageId, ')
          ..write('remoteMessageId: $remoteMessageId, ')
          ..write('syncAttempts: $syncAttempts, ')
          ..write('nextSyncAtMs: $nextSyncAtMs, ')
          ..write('lastSyncError: $lastSyncError, ')
          ..write('lastSyncAttemptAtMs: $lastSyncAttemptAtMs, ')
          ..write('lastSyncedAtMs: $lastSyncedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('mailMutationState: $mailMutationState, ')
          ..write('mailMutationAttempts: $mailMutationAttempts, ')
          ..write('nextMailMutationAtMs: $nextMailMutationAtMs, ')
          ..write('lastMailMutationError: $lastMailMutationError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    threadId,
    parentMessageId,
    subject,
    body,
    createdAtMs,
    syncState,
    rfcMessageId,
    remoteMessageId,
    syncAttempts,
    nextSyncAtMs,
    lastSyncError,
    lastSyncAttemptAtMs,
    lastSyncedAtMs,
    deletedAtMs,
    mailMutationState,
    mailMutationAttempts,
    nextMailMutationAtMs,
    lastMailMutationError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageRow &&
          other.id == this.id &&
          other.threadId == this.threadId &&
          other.parentMessageId == this.parentMessageId &&
          other.subject == this.subject &&
          other.body == this.body &&
          other.createdAtMs == this.createdAtMs &&
          other.syncState == this.syncState &&
          other.rfcMessageId == this.rfcMessageId &&
          other.remoteMessageId == this.remoteMessageId &&
          other.syncAttempts == this.syncAttempts &&
          other.nextSyncAtMs == this.nextSyncAtMs &&
          other.lastSyncError == this.lastSyncError &&
          other.lastSyncAttemptAtMs == this.lastSyncAttemptAtMs &&
          other.lastSyncedAtMs == this.lastSyncedAtMs &&
          other.deletedAtMs == this.deletedAtMs &&
          other.mailMutationState == this.mailMutationState &&
          other.mailMutationAttempts == this.mailMutationAttempts &&
          other.nextMailMutationAtMs == this.nextMailMutationAtMs &&
          other.lastMailMutationError == this.lastMailMutationError);
}

class MessageRowsCompanion extends UpdateCompanion<MessageRow> {
  final Value<String> id;
  final Value<String> threadId;
  final Value<String?> parentMessageId;
  final Value<String> subject;
  final Value<String> body;
  final Value<int> createdAtMs;
  final Value<String> syncState;
  final Value<String> rfcMessageId;
  final Value<String?> remoteMessageId;
  final Value<int> syncAttempts;
  final Value<int?> nextSyncAtMs;
  final Value<String?> lastSyncError;
  final Value<int?> lastSyncAttemptAtMs;
  final Value<int?> lastSyncedAtMs;
  final Value<int?> deletedAtMs;
  final Value<String> mailMutationState;
  final Value<int> mailMutationAttempts;
  final Value<int?> nextMailMutationAtMs;
  final Value<String?> lastMailMutationError;
  final Value<int> rowid;
  const MessageRowsCompanion({
    this.id = const Value.absent(),
    this.threadId = const Value.absent(),
    this.parentMessageId = const Value.absent(),
    this.subject = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rfcMessageId = const Value.absent(),
    this.remoteMessageId = const Value.absent(),
    this.syncAttempts = const Value.absent(),
    this.nextSyncAtMs = const Value.absent(),
    this.lastSyncError = const Value.absent(),
    this.lastSyncAttemptAtMs = const Value.absent(),
    this.lastSyncedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.mailMutationState = const Value.absent(),
    this.mailMutationAttempts = const Value.absent(),
    this.nextMailMutationAtMs = const Value.absent(),
    this.lastMailMutationError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessageRowsCompanion.insert({
    required String id,
    required String threadId,
    this.parentMessageId = const Value.absent(),
    required String subject,
    required String body,
    required int createdAtMs,
    this.syncState = const Value.absent(),
    this.rfcMessageId = const Value.absent(),
    this.remoteMessageId = const Value.absent(),
    this.syncAttempts = const Value.absent(),
    this.nextSyncAtMs = const Value.absent(),
    this.lastSyncError = const Value.absent(),
    this.lastSyncAttemptAtMs = const Value.absent(),
    this.lastSyncedAtMs = const Value.absent(),
    this.deletedAtMs = const Value.absent(),
    this.mailMutationState = const Value.absent(),
    this.mailMutationAttempts = const Value.absent(),
    this.nextMailMutationAtMs = const Value.absent(),
    this.lastMailMutationError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       threadId = Value(threadId),
       subject = Value(subject),
       body = Value(body),
       createdAtMs = Value(createdAtMs);
  static Insertable<MessageRow> custom({
    Expression<String>? id,
    Expression<String>? threadId,
    Expression<String>? parentMessageId,
    Expression<String>? subject,
    Expression<String>? body,
    Expression<int>? createdAtMs,
    Expression<String>? syncState,
    Expression<String>? rfcMessageId,
    Expression<String>? remoteMessageId,
    Expression<int>? syncAttempts,
    Expression<int>? nextSyncAtMs,
    Expression<String>? lastSyncError,
    Expression<int>? lastSyncAttemptAtMs,
    Expression<int>? lastSyncedAtMs,
    Expression<int>? deletedAtMs,
    Expression<String>? mailMutationState,
    Expression<int>? mailMutationAttempts,
    Expression<int>? nextMailMutationAtMs,
    Expression<String>? lastMailMutationError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (threadId != null) 'thread_id': threadId,
      if (parentMessageId != null) 'parent_message_id': parentMessageId,
      if (subject != null) 'subject': subject,
      if (body != null) 'body': body,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (syncState != null) 'sync_state': syncState,
      if (rfcMessageId != null) 'rfc_message_id': rfcMessageId,
      if (remoteMessageId != null) 'remote_message_id': remoteMessageId,
      if (syncAttempts != null) 'sync_attempts': syncAttempts,
      if (nextSyncAtMs != null) 'next_sync_at_ms': nextSyncAtMs,
      if (lastSyncError != null) 'last_sync_error': lastSyncError,
      if (lastSyncAttemptAtMs != null)
        'last_sync_attempt_at_ms': lastSyncAttemptAtMs,
      if (lastSyncedAtMs != null) 'last_synced_at_ms': lastSyncedAtMs,
      if (deletedAtMs != null) 'deleted_at_ms': deletedAtMs,
      if (mailMutationState != null) 'mail_mutation_state': mailMutationState,
      if (mailMutationAttempts != null)
        'mail_mutation_attempts': mailMutationAttempts,
      if (nextMailMutationAtMs != null)
        'next_mail_mutation_at_ms': nextMailMutationAtMs,
      if (lastMailMutationError != null)
        'last_mail_mutation_error': lastMailMutationError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessageRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? threadId,
    Value<String?>? parentMessageId,
    Value<String>? subject,
    Value<String>? body,
    Value<int>? createdAtMs,
    Value<String>? syncState,
    Value<String>? rfcMessageId,
    Value<String?>? remoteMessageId,
    Value<int>? syncAttempts,
    Value<int?>? nextSyncAtMs,
    Value<String?>? lastSyncError,
    Value<int?>? lastSyncAttemptAtMs,
    Value<int?>? lastSyncedAtMs,
    Value<int?>? deletedAtMs,
    Value<String>? mailMutationState,
    Value<int>? mailMutationAttempts,
    Value<int?>? nextMailMutationAtMs,
    Value<String?>? lastMailMutationError,
    Value<int>? rowid,
  }) {
    return MessageRowsCompanion(
      id: id ?? this.id,
      threadId: threadId ?? this.threadId,
      parentMessageId: parentMessageId ?? this.parentMessageId,
      subject: subject ?? this.subject,
      body: body ?? this.body,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      syncState: syncState ?? this.syncState,
      rfcMessageId: rfcMessageId ?? this.rfcMessageId,
      remoteMessageId: remoteMessageId ?? this.remoteMessageId,
      syncAttempts: syncAttempts ?? this.syncAttempts,
      nextSyncAtMs: nextSyncAtMs ?? this.nextSyncAtMs,
      lastSyncError: lastSyncError ?? this.lastSyncError,
      lastSyncAttemptAtMs: lastSyncAttemptAtMs ?? this.lastSyncAttemptAtMs,
      lastSyncedAtMs: lastSyncedAtMs ?? this.lastSyncedAtMs,
      deletedAtMs: deletedAtMs ?? this.deletedAtMs,
      mailMutationState: mailMutationState ?? this.mailMutationState,
      mailMutationAttempts: mailMutationAttempts ?? this.mailMutationAttempts,
      nextMailMutationAtMs: nextMailMutationAtMs ?? this.nextMailMutationAtMs,
      lastMailMutationError:
          lastMailMutationError ?? this.lastMailMutationError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<String>(threadId.value);
    }
    if (parentMessageId.present) {
      map['parent_message_id'] = Variable<String>(parentMessageId.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (rfcMessageId.present) {
      map['rfc_message_id'] = Variable<String>(rfcMessageId.value);
    }
    if (remoteMessageId.present) {
      map['remote_message_id'] = Variable<String>(remoteMessageId.value);
    }
    if (syncAttempts.present) {
      map['sync_attempts'] = Variable<int>(syncAttempts.value);
    }
    if (nextSyncAtMs.present) {
      map['next_sync_at_ms'] = Variable<int>(nextSyncAtMs.value);
    }
    if (lastSyncError.present) {
      map['last_sync_error'] = Variable<String>(lastSyncError.value);
    }
    if (lastSyncAttemptAtMs.present) {
      map['last_sync_attempt_at_ms'] = Variable<int>(lastSyncAttemptAtMs.value);
    }
    if (lastSyncedAtMs.present) {
      map['last_synced_at_ms'] = Variable<int>(lastSyncedAtMs.value);
    }
    if (deletedAtMs.present) {
      map['deleted_at_ms'] = Variable<int>(deletedAtMs.value);
    }
    if (mailMutationState.present) {
      map['mail_mutation_state'] = Variable<String>(mailMutationState.value);
    }
    if (mailMutationAttempts.present) {
      map['mail_mutation_attempts'] = Variable<int>(mailMutationAttempts.value);
    }
    if (nextMailMutationAtMs.present) {
      map['next_mail_mutation_at_ms'] = Variable<int>(
        nextMailMutationAtMs.value,
      );
    }
    if (lastMailMutationError.present) {
      map['last_mail_mutation_error'] = Variable<String>(
        lastMailMutationError.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessageRowsCompanion(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('parentMessageId: $parentMessageId, ')
          ..write('subject: $subject, ')
          ..write('body: $body, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('syncState: $syncState, ')
          ..write('rfcMessageId: $rfcMessageId, ')
          ..write('remoteMessageId: $remoteMessageId, ')
          ..write('syncAttempts: $syncAttempts, ')
          ..write('nextSyncAtMs: $nextSyncAtMs, ')
          ..write('lastSyncError: $lastSyncError, ')
          ..write('lastSyncAttemptAtMs: $lastSyncAttemptAtMs, ')
          ..write('lastSyncedAtMs: $lastSyncedAtMs, ')
          ..write('deletedAtMs: $deletedAtMs, ')
          ..write('mailMutationState: $mailMutationState, ')
          ..write('mailMutationAttempts: $mailMutationAttempts, ')
          ..write('nextMailMutationAtMs: $nextMailMutationAtMs, ')
          ..write('lastMailMutationError: $lastMailMutationError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataRowsTable extends SyncMetadataRows
    with TableInfo<$SyncMetadataRowsTable, SyncMetadataRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountKeyMeta = const VerificationMeta(
    'accountKey',
  );
  @override
  late final GeneratedColumn<String> accountKey = GeneratedColumn<String>(
    'account_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountEmailMeta = const VerificationMeta(
    'accountEmail',
  );
  @override
  late final GeneratedColumn<String> accountEmail = GeneratedColumn<String>(
    'account_email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteLabelIdMeta = const VerificationMeta(
    'remoteLabelId',
  );
  @override
  late final GeneratedColumn<String> remoteLabelId = GeneratedColumn<String>(
    'remote_label_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _historyIdMeta = const VerificationMeta(
    'historyId',
  );
  @override
  late final GeneratedColumn<String> historyId = GeneratedColumn<String>(
    'history_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastFullSyncAtMsMeta = const VerificationMeta(
    'lastFullSyncAtMs',
  );
  @override
  late final GeneratedColumn<int> lastFullSyncAtMs = GeneratedColumn<int>(
    'last_full_sync_at_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastIncrementalSyncAtMsMeta =
      const VerificationMeta('lastIncrementalSyncAtMs');
  @override
  late final GeneratedColumn<int> lastIncrementalSyncAtMs =
      GeneratedColumn<int>(
        'last_incremental_sync_at_ms',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    accountKey,
    accountEmail,
    remoteLabelId,
    historyId,
    lastFullSyncAtMs,
    lastIncrementalSyncAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetadataRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_key')) {
      context.handle(
        _accountKeyMeta,
        accountKey.isAcceptableOrUnknown(data['account_key']!, _accountKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_accountKeyMeta);
    }
    if (data.containsKey('account_email')) {
      context.handle(
        _accountEmailMeta,
        accountEmail.isAcceptableOrUnknown(
          data['account_email']!,
          _accountEmailMeta,
        ),
      );
    }
    if (data.containsKey('remote_label_id')) {
      context.handle(
        _remoteLabelIdMeta,
        remoteLabelId.isAcceptableOrUnknown(
          data['remote_label_id']!,
          _remoteLabelIdMeta,
        ),
      );
    }
    if (data.containsKey('history_id')) {
      context.handle(
        _historyIdMeta,
        historyId.isAcceptableOrUnknown(data['history_id']!, _historyIdMeta),
      );
    }
    if (data.containsKey('last_full_sync_at_ms')) {
      context.handle(
        _lastFullSyncAtMsMeta,
        lastFullSyncAtMs.isAcceptableOrUnknown(
          data['last_full_sync_at_ms']!,
          _lastFullSyncAtMsMeta,
        ),
      );
    }
    if (data.containsKey('last_incremental_sync_at_ms')) {
      context.handle(
        _lastIncrementalSyncAtMsMeta,
        lastIncrementalSyncAtMs.isAcceptableOrUnknown(
          data['last_incremental_sync_at_ms']!,
          _lastIncrementalSyncAtMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountKey};
  @override
  SyncMetadataRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataRow(
      accountKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_key'],
      )!,
      accountEmail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_email'],
      ),
      remoteLabelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_label_id'],
      ),
      historyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}history_id'],
      ),
      lastFullSyncAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_full_sync_at_ms'],
      ),
      lastIncrementalSyncAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_incremental_sync_at_ms'],
      ),
    );
  }

  @override
  $SyncMetadataRowsTable createAlias(String alias) {
    return $SyncMetadataRowsTable(attachedDatabase, alias);
  }
}

class SyncMetadataRow extends DataClass implements Insertable<SyncMetadataRow> {
  final String accountKey;
  final String? accountEmail;
  final String? remoteLabelId;
  final String? historyId;
  final int? lastFullSyncAtMs;
  final int? lastIncrementalSyncAtMs;
  const SyncMetadataRow({
    required this.accountKey,
    this.accountEmail,
    this.remoteLabelId,
    this.historyId,
    this.lastFullSyncAtMs,
    this.lastIncrementalSyncAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_key'] = Variable<String>(accountKey);
    if (!nullToAbsent || accountEmail != null) {
      map['account_email'] = Variable<String>(accountEmail);
    }
    if (!nullToAbsent || remoteLabelId != null) {
      map['remote_label_id'] = Variable<String>(remoteLabelId);
    }
    if (!nullToAbsent || historyId != null) {
      map['history_id'] = Variable<String>(historyId);
    }
    if (!nullToAbsent || lastFullSyncAtMs != null) {
      map['last_full_sync_at_ms'] = Variable<int>(lastFullSyncAtMs);
    }
    if (!nullToAbsent || lastIncrementalSyncAtMs != null) {
      map['last_incremental_sync_at_ms'] = Variable<int>(
        lastIncrementalSyncAtMs,
      );
    }
    return map;
  }

  SyncMetadataRowsCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataRowsCompanion(
      accountKey: Value(accountKey),
      accountEmail: accountEmail == null && nullToAbsent
          ? const Value.absent()
          : Value(accountEmail),
      remoteLabelId: remoteLabelId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteLabelId),
      historyId: historyId == null && nullToAbsent
          ? const Value.absent()
          : Value(historyId),
      lastFullSyncAtMs: lastFullSyncAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFullSyncAtMs),
      lastIncrementalSyncAtMs: lastIncrementalSyncAtMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastIncrementalSyncAtMs),
    );
  }

  factory SyncMetadataRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataRow(
      accountKey: serializer.fromJson<String>(json['accountKey']),
      accountEmail: serializer.fromJson<String?>(json['accountEmail']),
      remoteLabelId: serializer.fromJson<String?>(json['remoteLabelId']),
      historyId: serializer.fromJson<String?>(json['historyId']),
      lastFullSyncAtMs: serializer.fromJson<int?>(json['lastFullSyncAtMs']),
      lastIncrementalSyncAtMs: serializer.fromJson<int?>(
        json['lastIncrementalSyncAtMs'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountKey': serializer.toJson<String>(accountKey),
      'accountEmail': serializer.toJson<String?>(accountEmail),
      'remoteLabelId': serializer.toJson<String?>(remoteLabelId),
      'historyId': serializer.toJson<String?>(historyId),
      'lastFullSyncAtMs': serializer.toJson<int?>(lastFullSyncAtMs),
      'lastIncrementalSyncAtMs': serializer.toJson<int?>(
        lastIncrementalSyncAtMs,
      ),
    };
  }

  SyncMetadataRow copyWith({
    String? accountKey,
    Value<String?> accountEmail = const Value.absent(),
    Value<String?> remoteLabelId = const Value.absent(),
    Value<String?> historyId = const Value.absent(),
    Value<int?> lastFullSyncAtMs = const Value.absent(),
    Value<int?> lastIncrementalSyncAtMs = const Value.absent(),
  }) => SyncMetadataRow(
    accountKey: accountKey ?? this.accountKey,
    accountEmail: accountEmail.present ? accountEmail.value : this.accountEmail,
    remoteLabelId: remoteLabelId.present
        ? remoteLabelId.value
        : this.remoteLabelId,
    historyId: historyId.present ? historyId.value : this.historyId,
    lastFullSyncAtMs: lastFullSyncAtMs.present
        ? lastFullSyncAtMs.value
        : this.lastFullSyncAtMs,
    lastIncrementalSyncAtMs: lastIncrementalSyncAtMs.present
        ? lastIncrementalSyncAtMs.value
        : this.lastIncrementalSyncAtMs,
  );
  SyncMetadataRow copyWithCompanion(SyncMetadataRowsCompanion data) {
    return SyncMetadataRow(
      accountKey: data.accountKey.present
          ? data.accountKey.value
          : this.accountKey,
      accountEmail: data.accountEmail.present
          ? data.accountEmail.value
          : this.accountEmail,
      remoteLabelId: data.remoteLabelId.present
          ? data.remoteLabelId.value
          : this.remoteLabelId,
      historyId: data.historyId.present ? data.historyId.value : this.historyId,
      lastFullSyncAtMs: data.lastFullSyncAtMs.present
          ? data.lastFullSyncAtMs.value
          : this.lastFullSyncAtMs,
      lastIncrementalSyncAtMs: data.lastIncrementalSyncAtMs.present
          ? data.lastIncrementalSyncAtMs.value
          : this.lastIncrementalSyncAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataRow(')
          ..write('accountKey: $accountKey, ')
          ..write('accountEmail: $accountEmail, ')
          ..write('remoteLabelId: $remoteLabelId, ')
          ..write('historyId: $historyId, ')
          ..write('lastFullSyncAtMs: $lastFullSyncAtMs, ')
          ..write('lastIncrementalSyncAtMs: $lastIncrementalSyncAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    accountKey,
    accountEmail,
    remoteLabelId,
    historyId,
    lastFullSyncAtMs,
    lastIncrementalSyncAtMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataRow &&
          other.accountKey == this.accountKey &&
          other.accountEmail == this.accountEmail &&
          other.remoteLabelId == this.remoteLabelId &&
          other.historyId == this.historyId &&
          other.lastFullSyncAtMs == this.lastFullSyncAtMs &&
          other.lastIncrementalSyncAtMs == this.lastIncrementalSyncAtMs);
}

class SyncMetadataRowsCompanion extends UpdateCompanion<SyncMetadataRow> {
  final Value<String> accountKey;
  final Value<String?> accountEmail;
  final Value<String?> remoteLabelId;
  final Value<String?> historyId;
  final Value<int?> lastFullSyncAtMs;
  final Value<int?> lastIncrementalSyncAtMs;
  final Value<int> rowid;
  const SyncMetadataRowsCompanion({
    this.accountKey = const Value.absent(),
    this.accountEmail = const Value.absent(),
    this.remoteLabelId = const Value.absent(),
    this.historyId = const Value.absent(),
    this.lastFullSyncAtMs = const Value.absent(),
    this.lastIncrementalSyncAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataRowsCompanion.insert({
    required String accountKey,
    this.accountEmail = const Value.absent(),
    this.remoteLabelId = const Value.absent(),
    this.historyId = const Value.absent(),
    this.lastFullSyncAtMs = const Value.absent(),
    this.lastIncrementalSyncAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : accountKey = Value(accountKey);
  static Insertable<SyncMetadataRow> custom({
    Expression<String>? accountKey,
    Expression<String>? accountEmail,
    Expression<String>? remoteLabelId,
    Expression<String>? historyId,
    Expression<int>? lastFullSyncAtMs,
    Expression<int>? lastIncrementalSyncAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountKey != null) 'account_key': accountKey,
      if (accountEmail != null) 'account_email': accountEmail,
      if (remoteLabelId != null) 'remote_label_id': remoteLabelId,
      if (historyId != null) 'history_id': historyId,
      if (lastFullSyncAtMs != null) 'last_full_sync_at_ms': lastFullSyncAtMs,
      if (lastIncrementalSyncAtMs != null)
        'last_incremental_sync_at_ms': lastIncrementalSyncAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataRowsCompanion copyWith({
    Value<String>? accountKey,
    Value<String?>? accountEmail,
    Value<String?>? remoteLabelId,
    Value<String?>? historyId,
    Value<int?>? lastFullSyncAtMs,
    Value<int?>? lastIncrementalSyncAtMs,
    Value<int>? rowid,
  }) {
    return SyncMetadataRowsCompanion(
      accountKey: accountKey ?? this.accountKey,
      accountEmail: accountEmail ?? this.accountEmail,
      remoteLabelId: remoteLabelId ?? this.remoteLabelId,
      historyId: historyId ?? this.historyId,
      lastFullSyncAtMs: lastFullSyncAtMs ?? this.lastFullSyncAtMs,
      lastIncrementalSyncAtMs:
          lastIncrementalSyncAtMs ?? this.lastIncrementalSyncAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountKey.present) {
      map['account_key'] = Variable<String>(accountKey.value);
    }
    if (accountEmail.present) {
      map['account_email'] = Variable<String>(accountEmail.value);
    }
    if (remoteLabelId.present) {
      map['remote_label_id'] = Variable<String>(remoteLabelId.value);
    }
    if (historyId.present) {
      map['history_id'] = Variable<String>(historyId.value);
    }
    if (lastFullSyncAtMs.present) {
      map['last_full_sync_at_ms'] = Variable<int>(lastFullSyncAtMs.value);
    }
    if (lastIncrementalSyncAtMs.present) {
      map['last_incremental_sync_at_ms'] = Variable<int>(
        lastIncrementalSyncAtMs.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataRowsCompanion(')
          ..write('accountKey: $accountKey, ')
          ..write('accountEmail: $accountEmail, ')
          ..write('remoteLabelId: $remoteLabelId, ')
          ..write('historyId: $historyId, ')
          ..write('lastFullSyncAtMs: $lastFullSyncAtMs, ')
          ..write('lastIncrementalSyncAtMs: $lastIncrementalSyncAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftRowsTable extends DraftRows
    with TableInfo<$DraftRowsTable, DraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<String> threadId = GeneratedColumn<String>(
    'thread_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES thread_rows (id)',
    ),
  );
  static const VerificationMeta _parentMessageIdMeta = const VerificationMeta(
    'parentMessageId',
  );
  @override
  late final GeneratedColumn<String> parentMessageId = GeneratedColumn<String>(
    'parent_message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES message_rows (id)',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMsMeta = const VerificationMeta(
    'updatedAtMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
    'updated_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    threadId,
    parentMessageId,
    body,
    updatedAtMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_threadIdMeta);
    }
    if (data.containsKey('parent_message_id')) {
      context.handle(
        _parentMessageIdMeta,
        parentMessageId.isAcceptableOrUnknown(
          data['parent_message_id']!,
          _parentMessageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parentMessageIdMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
        _updatedAtMsMeta,
        updatedAtMs.isAcceptableOrUnknown(
          data['updated_at_ms']!,
          _updatedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {threadId, parentMessageId};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thread_id'],
      )!,
      parentMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_message_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      updatedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_ms'],
      )!,
    );
  }

  @override
  $DraftRowsTable createAlias(String alias) {
    return $DraftRowsTable(attachedDatabase, alias);
  }
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final String threadId;
  final String parentMessageId;
  final String body;
  final int updatedAtMs;
  const DraftRow({
    required this.threadId,
    required this.parentMessageId,
    required this.body,
    required this.updatedAtMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['thread_id'] = Variable<String>(threadId);
    map['parent_message_id'] = Variable<String>(parentMessageId);
    map['body'] = Variable<String>(body);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  DraftRowsCompanion toCompanion(bool nullToAbsent) {
    return DraftRowsCompanion(
      threadId: Value(threadId),
      parentMessageId: Value(parentMessageId),
      body: Value(body),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory DraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      threadId: serializer.fromJson<String>(json['threadId']),
      parentMessageId: serializer.fromJson<String>(json['parentMessageId']),
      body: serializer.fromJson<String>(json['body']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'threadId': serializer.toJson<String>(threadId),
      'parentMessageId': serializer.toJson<String>(parentMessageId),
      'body': serializer.toJson<String>(body),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  DraftRow copyWith({
    String? threadId,
    String? parentMessageId,
    String? body,
    int? updatedAtMs,
  }) => DraftRow(
    threadId: threadId ?? this.threadId,
    parentMessageId: parentMessageId ?? this.parentMessageId,
    body: body ?? this.body,
    updatedAtMs: updatedAtMs ?? this.updatedAtMs,
  );
  DraftRow copyWithCompanion(DraftRowsCompanion data) {
    return DraftRow(
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      parentMessageId: data.parentMessageId.present
          ? data.parentMessageId.value
          : this.parentMessageId,
      body: data.body.present ? data.body.value : this.body,
      updatedAtMs: data.updatedAtMs.present
          ? data.updatedAtMs.value
          : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('threadId: $threadId, ')
          ..write('parentMessageId: $parentMessageId, ')
          ..write('body: $body, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(threadId, parentMessageId, body, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.threadId == this.threadId &&
          other.parentMessageId == this.parentMessageId &&
          other.body == this.body &&
          other.updatedAtMs == this.updatedAtMs);
}

class DraftRowsCompanion extends UpdateCompanion<DraftRow> {
  final Value<String> threadId;
  final Value<String> parentMessageId;
  final Value<String> body;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const DraftRowsCompanion({
    this.threadId = const Value.absent(),
    this.parentMessageId = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftRowsCompanion.insert({
    required String threadId,
    required String parentMessageId,
    required String body,
    required int updatedAtMs,
    this.rowid = const Value.absent(),
  }) : threadId = Value(threadId),
       parentMessageId = Value(parentMessageId),
       body = Value(body),
       updatedAtMs = Value(updatedAtMs);
  static Insertable<DraftRow> custom({
    Expression<String>? threadId,
    Expression<String>? parentMessageId,
    Expression<String>? body,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (threadId != null) 'thread_id': threadId,
      if (parentMessageId != null) 'parent_message_id': parentMessageId,
      if (body != null) 'body': body,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftRowsCompanion copyWith({
    Value<String>? threadId,
    Value<String>? parentMessageId,
    Value<String>? body,
    Value<int>? updatedAtMs,
    Value<int>? rowid,
  }) {
    return DraftRowsCompanion(
      threadId: threadId ?? this.threadId,
      parentMessageId: parentMessageId ?? this.parentMessageId,
      body: body ?? this.body,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (threadId.present) {
      map['thread_id'] = Variable<String>(threadId.value);
    }
    if (parentMessageId.present) {
      map['parent_message_id'] = Variable<String>(parentMessageId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftRowsCompanion(')
          ..write('threadId: $threadId, ')
          ..write('parentMessageId: $parentMessageId, ')
          ..write('body: $body, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ThreadRowsTable threadRows = $ThreadRowsTable(this);
  late final $MessageRowsTable messageRows = $MessageRowsTable(this);
  late final $SyncMetadataRowsTable syncMetadataRows = $SyncMetadataRowsTable(
    this,
  );
  late final $DraftRowsTable draftRows = $DraftRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    threadRows,
    messageRows,
    syncMetadataRows,
    draftRows,
  ];
}

typedef $$ThreadRowsTableCreateCompanionBuilder =
    ThreadRowsCompanion Function({
      required String id,
      required String subject,
      required int createdAtMs,
      required int updatedAtMs,
      Value<String?> remoteThreadId,
      Value<int> rowid,
    });
typedef $$ThreadRowsTableUpdateCompanionBuilder =
    ThreadRowsCompanion Function({
      Value<String> id,
      Value<String> subject,
      Value<int> createdAtMs,
      Value<int> updatedAtMs,
      Value<String?> remoteThreadId,
      Value<int> rowid,
    });

final class $$ThreadRowsTableReferences
    extends BaseReferences<_$AppDatabase, $ThreadRowsTable, ThreadRow> {
  $$ThreadRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MessageRowsTable, List<MessageRow>>
  _messageRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.messageRows,
    aliasName: 'thread_rows__id__message_rows__thread_id',
  );

  $$MessageRowsTableProcessedTableManager get messageRowsRefs {
    final manager = $$MessageRowsTableTableManager(
      $_db,
      $_db.messageRows,
    ).filter((f) => f.threadId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_messageRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DraftRowsTable, List<DraftRow>>
  _draftRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.draftRows,
    aliasName: 'thread_rows__id__draft_rows__thread_id',
  );

  $$DraftRowsTableProcessedTableManager get draftRowsRefs {
    final manager = $$DraftRowsTableTableManager(
      $_db,
      $_db.draftRows,
    ).filter((f) => f.threadId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_draftRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ThreadRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ThreadRowsTable> {
  $$ThreadRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteThreadId => $composableBuilder(
    column: $table.remoteThreadId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> messageRowsRefs(
    Expression<bool> Function($$MessageRowsTableFilterComposer f) f,
  ) {
    final $$MessageRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messageRows,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessageRowsTableFilterComposer(
            $db: $db,
            $table: $db.messageRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> draftRowsRefs(
    Expression<bool> Function($$DraftRowsTableFilterComposer f) f,
  ) {
    final $$DraftRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftRows,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftRowsTableFilterComposer(
            $db: $db,
            $table: $db.draftRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ThreadRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ThreadRowsTable> {
  $$ThreadRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteThreadId => $composableBuilder(
    column: $table.remoteThreadId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ThreadRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThreadRowsTable> {
  $$ThreadRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteThreadId => $composableBuilder(
    column: $table.remoteThreadId,
    builder: (column) => column,
  );

  Expression<T> messageRowsRefs<T extends Object>(
    Expression<T> Function($$MessageRowsTableAnnotationComposer a) f,
  ) {
    final $$MessageRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messageRows,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessageRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.messageRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> draftRowsRefs<T extends Object>(
    Expression<T> Function($$DraftRowsTableAnnotationComposer a) f,
  ) {
    final $$DraftRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftRows,
      getReferencedColumn: (t) => t.threadId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.draftRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ThreadRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThreadRowsTable,
          ThreadRow,
          $$ThreadRowsTableFilterComposer,
          $$ThreadRowsTableOrderingComposer,
          $$ThreadRowsTableAnnotationComposer,
          $$ThreadRowsTableCreateCompanionBuilder,
          $$ThreadRowsTableUpdateCompanionBuilder,
          (ThreadRow, $$ThreadRowsTableReferences),
          ThreadRow,
          PrefetchHooks Function({bool messageRowsRefs, bool draftRowsRefs})
        > {
  $$ThreadRowsTableTableManager(_$AppDatabase db, $ThreadRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThreadRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThreadRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThreadRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<String?> remoteThreadId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ThreadRowsCompanion(
                id: id,
                subject: subject,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                remoteThreadId: remoteThreadId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subject,
                required int createdAtMs,
                required int updatedAtMs,
                Value<String?> remoteThreadId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ThreadRowsCompanion.insert(
                id: id,
                subject: subject,
                createdAtMs: createdAtMs,
                updatedAtMs: updatedAtMs,
                remoteThreadId: remoteThreadId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ThreadRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({messageRowsRefs = false, draftRowsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (messageRowsRefs) db.messageRows,
                    if (draftRowsRefs) db.draftRows,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (messageRowsRefs)
                        await $_getPrefetchedData<
                          ThreadRow,
                          $ThreadRowsTable,
                          MessageRow
                        >(
                          currentTable: table,
                          referencedTable: $$ThreadRowsTableReferences
                              ._messageRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ThreadRowsTableReferences(
                                db,
                                table,
                                p0,
                              ).messageRowsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.threadId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (draftRowsRefs)
                        await $_getPrefetchedData<
                          ThreadRow,
                          $ThreadRowsTable,
                          DraftRow
                        >(
                          currentTable: table,
                          referencedTable: $$ThreadRowsTableReferences
                              ._draftRowsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ThreadRowsTableReferences(
                                db,
                                table,
                                p0,
                              ).draftRowsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.threadId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ThreadRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThreadRowsTable,
      ThreadRow,
      $$ThreadRowsTableFilterComposer,
      $$ThreadRowsTableOrderingComposer,
      $$ThreadRowsTableAnnotationComposer,
      $$ThreadRowsTableCreateCompanionBuilder,
      $$ThreadRowsTableUpdateCompanionBuilder,
      (ThreadRow, $$ThreadRowsTableReferences),
      ThreadRow,
      PrefetchHooks Function({bool messageRowsRefs, bool draftRowsRefs})
    >;
typedef $$MessageRowsTableCreateCompanionBuilder =
    MessageRowsCompanion Function({
      required String id,
      required String threadId,
      Value<String?> parentMessageId,
      required String subject,
      required String body,
      required int createdAtMs,
      Value<String> syncState,
      Value<String> rfcMessageId,
      Value<String?> remoteMessageId,
      Value<int> syncAttempts,
      Value<int?> nextSyncAtMs,
      Value<String?> lastSyncError,
      Value<int?> lastSyncAttemptAtMs,
      Value<int?> lastSyncedAtMs,
      Value<int?> deletedAtMs,
      Value<String> mailMutationState,
      Value<int> mailMutationAttempts,
      Value<int?> nextMailMutationAtMs,
      Value<String?> lastMailMutationError,
      Value<int> rowid,
    });
typedef $$MessageRowsTableUpdateCompanionBuilder =
    MessageRowsCompanion Function({
      Value<String> id,
      Value<String> threadId,
      Value<String?> parentMessageId,
      Value<String> subject,
      Value<String> body,
      Value<int> createdAtMs,
      Value<String> syncState,
      Value<String> rfcMessageId,
      Value<String?> remoteMessageId,
      Value<int> syncAttempts,
      Value<int?> nextSyncAtMs,
      Value<String?> lastSyncError,
      Value<int?> lastSyncAttemptAtMs,
      Value<int?> lastSyncedAtMs,
      Value<int?> deletedAtMs,
      Value<String> mailMutationState,
      Value<int> mailMutationAttempts,
      Value<int?> nextMailMutationAtMs,
      Value<String?> lastMailMutationError,
      Value<int> rowid,
    });

final class $$MessageRowsTableReferences
    extends BaseReferences<_$AppDatabase, $MessageRowsTable, MessageRow> {
  $$MessageRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ThreadRowsTable _threadIdTable(_$AppDatabase db) =>
      db.threadRows.createAlias('message_rows__thread_id__thread_rows__id');

  $$ThreadRowsTableProcessedTableManager get threadId {
    final $_column = $_itemColumn<String>('thread_id')!;

    final manager = $$ThreadRowsTableTableManager(
      $_db,
      $_db.threadRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_threadIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DraftRowsTable, List<DraftRow>>
  _draftRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.draftRows,
    aliasName: 'message_rows__id__draft_rows__parent_message_id',
  );

  $$DraftRowsTableProcessedTableManager get draftRowsRefs {
    final manager = $$DraftRowsTableTableManager($_db, $_db.draftRows).filter(
      (f) => f.parentMessageId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_draftRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MessageRowsTableFilterComposer
    extends Composer<_$AppDatabase, $MessageRowsTable> {
  $$MessageRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentMessageId => $composableBuilder(
    column: $table.parentMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rfcMessageId => $composableBuilder(
    column: $table.rfcMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteMessageId => $composableBuilder(
    column: $table.remoteMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextSyncAtMs => $composableBuilder(
    column: $table.nextSyncAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSyncError => $composableBuilder(
    column: $table.lastSyncError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSyncAttemptAtMs => $composableBuilder(
    column: $table.lastSyncAttemptAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSyncedAtMs => $composableBuilder(
    column: $table.lastSyncedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mailMutationState => $composableBuilder(
    column: $table.mailMutationState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mailMutationAttempts => $composableBuilder(
    column: $table.mailMutationAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextMailMutationAtMs => $composableBuilder(
    column: $table.nextMailMutationAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastMailMutationError => $composableBuilder(
    column: $table.lastMailMutationError,
    builder: (column) => ColumnFilters(column),
  );

  $$ThreadRowsTableFilterComposer get threadId {
    final $$ThreadRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.threadRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThreadRowsTableFilterComposer(
            $db: $db,
            $table: $db.threadRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> draftRowsRefs(
    Expression<bool> Function($$DraftRowsTableFilterComposer f) f,
  ) {
    final $$DraftRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftRows,
      getReferencedColumn: (t) => t.parentMessageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftRowsTableFilterComposer(
            $db: $db,
            $table: $db.draftRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessageRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $MessageRowsTable> {
  $$MessageRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentMessageId => $composableBuilder(
    column: $table.parentMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rfcMessageId => $composableBuilder(
    column: $table.rfcMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteMessageId => $composableBuilder(
    column: $table.remoteMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextSyncAtMs => $composableBuilder(
    column: $table.nextSyncAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSyncError => $composableBuilder(
    column: $table.lastSyncError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSyncAttemptAtMs => $composableBuilder(
    column: $table.lastSyncAttemptAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSyncedAtMs => $composableBuilder(
    column: $table.lastSyncedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mailMutationState => $composableBuilder(
    column: $table.mailMutationState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mailMutationAttempts => $composableBuilder(
    column: $table.mailMutationAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextMailMutationAtMs => $composableBuilder(
    column: $table.nextMailMutationAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastMailMutationError => $composableBuilder(
    column: $table.lastMailMutationError,
    builder: (column) => ColumnOrderings(column),
  );

  $$ThreadRowsTableOrderingComposer get threadId {
    final $$ThreadRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.threadRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThreadRowsTableOrderingComposer(
            $db: $db,
            $table: $db.threadRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessageRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessageRowsTable> {
  $$MessageRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get parentMessageId => $composableBuilder(
    column: $table.parentMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get rfcMessageId => $composableBuilder(
    column: $table.rfcMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteMessageId => $composableBuilder(
    column: $table.remoteMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncAttempts => $composableBuilder(
    column: $table.syncAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextSyncAtMs => $composableBuilder(
    column: $table.nextSyncAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastSyncError => $composableBuilder(
    column: $table.lastSyncError,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSyncAttemptAtMs => $composableBuilder(
    column: $table.lastSyncAttemptAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSyncedAtMs => $composableBuilder(
    column: $table.lastSyncedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAtMs => $composableBuilder(
    column: $table.deletedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mailMutationState => $composableBuilder(
    column: $table.mailMutationState,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mailMutationAttempts => $composableBuilder(
    column: $table.mailMutationAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextMailMutationAtMs => $composableBuilder(
    column: $table.nextMailMutationAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastMailMutationError => $composableBuilder(
    column: $table.lastMailMutationError,
    builder: (column) => column,
  );

  $$ThreadRowsTableAnnotationComposer get threadId {
    final $$ThreadRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.threadRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThreadRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.threadRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> draftRowsRefs<T extends Object>(
    Expression<T> Function($$DraftRowsTableAnnotationComposer a) f,
  ) {
    final $$DraftRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.draftRows,
      getReferencedColumn: (t) => t.parentMessageId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.draftRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MessageRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessageRowsTable,
          MessageRow,
          $$MessageRowsTableFilterComposer,
          $$MessageRowsTableOrderingComposer,
          $$MessageRowsTableAnnotationComposer,
          $$MessageRowsTableCreateCompanionBuilder,
          $$MessageRowsTableUpdateCompanionBuilder,
          (MessageRow, $$MessageRowsTableReferences),
          MessageRow,
          PrefetchHooks Function({bool threadId, bool draftRowsRefs})
        > {
  $$MessageRowsTableTableManager(_$AppDatabase db, $MessageRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessageRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessageRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessageRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> threadId = const Value.absent(),
                Value<String?> parentMessageId = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String> rfcMessageId = const Value.absent(),
                Value<String?> remoteMessageId = const Value.absent(),
                Value<int> syncAttempts = const Value.absent(),
                Value<int?> nextSyncAtMs = const Value.absent(),
                Value<String?> lastSyncError = const Value.absent(),
                Value<int?> lastSyncAttemptAtMs = const Value.absent(),
                Value<int?> lastSyncedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<String> mailMutationState = const Value.absent(),
                Value<int> mailMutationAttempts = const Value.absent(),
                Value<int?> nextMailMutationAtMs = const Value.absent(),
                Value<String?> lastMailMutationError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageRowsCompanion(
                id: id,
                threadId: threadId,
                parentMessageId: parentMessageId,
                subject: subject,
                body: body,
                createdAtMs: createdAtMs,
                syncState: syncState,
                rfcMessageId: rfcMessageId,
                remoteMessageId: remoteMessageId,
                syncAttempts: syncAttempts,
                nextSyncAtMs: nextSyncAtMs,
                lastSyncError: lastSyncError,
                lastSyncAttemptAtMs: lastSyncAttemptAtMs,
                lastSyncedAtMs: lastSyncedAtMs,
                deletedAtMs: deletedAtMs,
                mailMutationState: mailMutationState,
                mailMutationAttempts: mailMutationAttempts,
                nextMailMutationAtMs: nextMailMutationAtMs,
                lastMailMutationError: lastMailMutationError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String threadId,
                Value<String?> parentMessageId = const Value.absent(),
                required String subject,
                required String body,
                required int createdAtMs,
                Value<String> syncState = const Value.absent(),
                Value<String> rfcMessageId = const Value.absent(),
                Value<String?> remoteMessageId = const Value.absent(),
                Value<int> syncAttempts = const Value.absent(),
                Value<int?> nextSyncAtMs = const Value.absent(),
                Value<String?> lastSyncError = const Value.absent(),
                Value<int?> lastSyncAttemptAtMs = const Value.absent(),
                Value<int?> lastSyncedAtMs = const Value.absent(),
                Value<int?> deletedAtMs = const Value.absent(),
                Value<String> mailMutationState = const Value.absent(),
                Value<int> mailMutationAttempts = const Value.absent(),
                Value<int?> nextMailMutationAtMs = const Value.absent(),
                Value<String?> lastMailMutationError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageRowsCompanion.insert(
                id: id,
                threadId: threadId,
                parentMessageId: parentMessageId,
                subject: subject,
                body: body,
                createdAtMs: createdAtMs,
                syncState: syncState,
                rfcMessageId: rfcMessageId,
                remoteMessageId: remoteMessageId,
                syncAttempts: syncAttempts,
                nextSyncAtMs: nextSyncAtMs,
                lastSyncError: lastSyncError,
                lastSyncAttemptAtMs: lastSyncAttemptAtMs,
                lastSyncedAtMs: lastSyncedAtMs,
                deletedAtMs: deletedAtMs,
                mailMutationState: mailMutationState,
                mailMutationAttempts: mailMutationAttempts,
                nextMailMutationAtMs: nextMailMutationAtMs,
                lastMailMutationError: lastMailMutationError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MessageRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({threadId = false, draftRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (draftRowsRefs) db.draftRows],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (threadId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.threadId,
                                referencedTable: $$MessageRowsTableReferences
                                    ._threadIdTable(db),
                                referencedColumn: $$MessageRowsTableReferences
                                    ._threadIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (draftRowsRefs)
                    await $_getPrefetchedData<
                      MessageRow,
                      $MessageRowsTable,
                      DraftRow
                    >(
                      currentTable: table,
                      referencedTable: $$MessageRowsTableReferences
                          ._draftRowsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MessageRowsTableReferences(
                            db,
                            table,
                            p0,
                          ).draftRowsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.parentMessageId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MessageRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessageRowsTable,
      MessageRow,
      $$MessageRowsTableFilterComposer,
      $$MessageRowsTableOrderingComposer,
      $$MessageRowsTableAnnotationComposer,
      $$MessageRowsTableCreateCompanionBuilder,
      $$MessageRowsTableUpdateCompanionBuilder,
      (MessageRow, $$MessageRowsTableReferences),
      MessageRow,
      PrefetchHooks Function({bool threadId, bool draftRowsRefs})
    >;
typedef $$SyncMetadataRowsTableCreateCompanionBuilder =
    SyncMetadataRowsCompanion Function({
      required String accountKey,
      Value<String?> accountEmail,
      Value<String?> remoteLabelId,
      Value<String?> historyId,
      Value<int?> lastFullSyncAtMs,
      Value<int?> lastIncrementalSyncAtMs,
      Value<int> rowid,
    });
typedef $$SyncMetadataRowsTableUpdateCompanionBuilder =
    SyncMetadataRowsCompanion Function({
      Value<String> accountKey,
      Value<String?> accountEmail,
      Value<String?> remoteLabelId,
      Value<String?> historyId,
      Value<int?> lastFullSyncAtMs,
      Value<int?> lastIncrementalSyncAtMs,
      Value<int> rowid,
    });

class $$SyncMetadataRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataRowsTable> {
  $$SyncMetadataRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountKey => $composableBuilder(
    column: $table.accountKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountEmail => $composableBuilder(
    column: $table.accountEmail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteLabelId => $composableBuilder(
    column: $table.remoteLabelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get historyId => $composableBuilder(
    column: $table.historyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastFullSyncAtMs => $composableBuilder(
    column: $table.lastFullSyncAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastIncrementalSyncAtMs => $composableBuilder(
    column: $table.lastIncrementalSyncAtMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetadataRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataRowsTable> {
  $$SyncMetadataRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountKey => $composableBuilder(
    column: $table.accountKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountEmail => $composableBuilder(
    column: $table.accountEmail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteLabelId => $composableBuilder(
    column: $table.remoteLabelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get historyId => $composableBuilder(
    column: $table.historyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastFullSyncAtMs => $composableBuilder(
    column: $table.lastFullSyncAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastIncrementalSyncAtMs => $composableBuilder(
    column: $table.lastIncrementalSyncAtMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetadataRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataRowsTable> {
  $$SyncMetadataRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountKey => $composableBuilder(
    column: $table.accountKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountEmail => $composableBuilder(
    column: $table.accountEmail,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteLabelId => $composableBuilder(
    column: $table.remoteLabelId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get historyId =>
      $composableBuilder(column: $table.historyId, builder: (column) => column);

  GeneratedColumn<int> get lastFullSyncAtMs => $composableBuilder(
    column: $table.lastFullSyncAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastIncrementalSyncAtMs => $composableBuilder(
    column: $table.lastIncrementalSyncAtMs,
    builder: (column) => column,
  );
}

class $$SyncMetadataRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetadataRowsTable,
          SyncMetadataRow,
          $$SyncMetadataRowsTableFilterComposer,
          $$SyncMetadataRowsTableOrderingComposer,
          $$SyncMetadataRowsTableAnnotationComposer,
          $$SyncMetadataRowsTableCreateCompanionBuilder,
          $$SyncMetadataRowsTableUpdateCompanionBuilder,
          (
            SyncMetadataRow,
            BaseReferences<
              _$AppDatabase,
              $SyncMetadataRowsTable,
              SyncMetadataRow
            >,
          ),
          SyncMetadataRow,
          PrefetchHooks Function()
        > {
  $$SyncMetadataRowsTableTableManager(
    _$AppDatabase db,
    $SyncMetadataRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountKey = const Value.absent(),
                Value<String?> accountEmail = const Value.absent(),
                Value<String?> remoteLabelId = const Value.absent(),
                Value<String?> historyId = const Value.absent(),
                Value<int?> lastFullSyncAtMs = const Value.absent(),
                Value<int?> lastIncrementalSyncAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataRowsCompanion(
                accountKey: accountKey,
                accountEmail: accountEmail,
                remoteLabelId: remoteLabelId,
                historyId: historyId,
                lastFullSyncAtMs: lastFullSyncAtMs,
                lastIncrementalSyncAtMs: lastIncrementalSyncAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountKey,
                Value<String?> accountEmail = const Value.absent(),
                Value<String?> remoteLabelId = const Value.absent(),
                Value<String?> historyId = const Value.absent(),
                Value<int?> lastFullSyncAtMs = const Value.absent(),
                Value<int?> lastIncrementalSyncAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataRowsCompanion.insert(
                accountKey: accountKey,
                accountEmail: accountEmail,
                remoteLabelId: remoteLabelId,
                historyId: historyId,
                lastFullSyncAtMs: lastFullSyncAtMs,
                lastIncrementalSyncAtMs: lastIncrementalSyncAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetadataRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetadataRowsTable,
      SyncMetadataRow,
      $$SyncMetadataRowsTableFilterComposer,
      $$SyncMetadataRowsTableOrderingComposer,
      $$SyncMetadataRowsTableAnnotationComposer,
      $$SyncMetadataRowsTableCreateCompanionBuilder,
      $$SyncMetadataRowsTableUpdateCompanionBuilder,
      (
        SyncMetadataRow,
        BaseReferences<_$AppDatabase, $SyncMetadataRowsTable, SyncMetadataRow>,
      ),
      SyncMetadataRow,
      PrefetchHooks Function()
    >;
typedef $$DraftRowsTableCreateCompanionBuilder =
    DraftRowsCompanion Function({
      required String threadId,
      required String parentMessageId,
      required String body,
      required int updatedAtMs,
      Value<int> rowid,
    });
typedef $$DraftRowsTableUpdateCompanionBuilder =
    DraftRowsCompanion Function({
      Value<String> threadId,
      Value<String> parentMessageId,
      Value<String> body,
      Value<int> updatedAtMs,
      Value<int> rowid,
    });

final class $$DraftRowsTableReferences
    extends BaseReferences<_$AppDatabase, $DraftRowsTable, DraftRow> {
  $$DraftRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ThreadRowsTable _threadIdTable(_$AppDatabase db) =>
      db.threadRows.createAlias('draft_rows__thread_id__thread_rows__id');

  $$ThreadRowsTableProcessedTableManager get threadId {
    final $_column = $_itemColumn<String>('thread_id')!;

    final manager = $$ThreadRowsTableTableManager(
      $_db,
      $_db.threadRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_threadIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MessageRowsTable _parentMessageIdTable(_$AppDatabase db) => db
      .messageRows
      .createAlias('draft_rows__parent_message_id__message_rows__id');

  $$MessageRowsTableProcessedTableManager get parentMessageId {
    final $_column = $_itemColumn<String>('parent_message_id')!;

    final manager = $$MessageRowsTableTableManager(
      $_db,
      $_db.messageRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentMessageIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DraftRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftRowsTable> {
  $$DraftRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  $$ThreadRowsTableFilterComposer get threadId {
    final $$ThreadRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.threadRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThreadRowsTableFilterComposer(
            $db: $db,
            $table: $db.threadRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessageRowsTableFilterComposer get parentMessageId {
    final $$MessageRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentMessageId,
      referencedTable: $db.messageRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessageRowsTableFilterComposer(
            $db: $db,
            $table: $db.messageRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftRowsTable> {
  $$DraftRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$ThreadRowsTableOrderingComposer get threadId {
    final $$ThreadRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.threadRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThreadRowsTableOrderingComposer(
            $db: $db,
            $table: $db.threadRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessageRowsTableOrderingComposer get parentMessageId {
    final $$MessageRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentMessageId,
      referencedTable: $db.messageRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessageRowsTableOrderingComposer(
            $db: $db,
            $table: $db.messageRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftRowsTable> {
  $$DraftRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
    column: $table.updatedAtMs,
    builder: (column) => column,
  );

  $$ThreadRowsTableAnnotationComposer get threadId {
    final $$ThreadRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.threadId,
      referencedTable: $db.threadRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThreadRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.threadRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MessageRowsTableAnnotationComposer get parentMessageId {
    final $$MessageRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentMessageId,
      referencedTable: $db.messageRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessageRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.messageRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftRowsTable,
          DraftRow,
          $$DraftRowsTableFilterComposer,
          $$DraftRowsTableOrderingComposer,
          $$DraftRowsTableAnnotationComposer,
          $$DraftRowsTableCreateCompanionBuilder,
          $$DraftRowsTableUpdateCompanionBuilder,
          (DraftRow, $$DraftRowsTableReferences),
          DraftRow,
          PrefetchHooks Function({bool threadId, bool parentMessageId})
        > {
  $$DraftRowsTableTableManager(_$AppDatabase db, $DraftRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> threadId = const Value.absent(),
                Value<String> parentMessageId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> updatedAtMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftRowsCompanion(
                threadId: threadId,
                parentMessageId: parentMessageId,
                body: body,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String threadId,
                required String parentMessageId,
                required String body,
                required int updatedAtMs,
                Value<int> rowid = const Value.absent(),
              }) => DraftRowsCompanion.insert(
                threadId: threadId,
                parentMessageId: parentMessageId,
                body: body,
                updatedAtMs: updatedAtMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DraftRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({threadId = false, parentMessageId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (threadId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.threadId,
                                referencedTable: $$DraftRowsTableReferences
                                    ._threadIdTable(db),
                                referencedColumn: $$DraftRowsTableReferences
                                    ._threadIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (parentMessageId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.parentMessageId,
                                referencedTable: $$DraftRowsTableReferences
                                    ._parentMessageIdTable(db),
                                referencedColumn: $$DraftRowsTableReferences
                                    ._parentMessageIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DraftRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftRowsTable,
      DraftRow,
      $$DraftRowsTableFilterComposer,
      $$DraftRowsTableOrderingComposer,
      $$DraftRowsTableAnnotationComposer,
      $$DraftRowsTableCreateCompanionBuilder,
      $$DraftRowsTableUpdateCompanionBuilder,
      (DraftRow, $$DraftRowsTableReferences),
      DraftRow,
      PrefetchHooks Function({bool threadId, bool parentMessageId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ThreadRowsTableTableManager get threadRows =>
      $$ThreadRowsTableTableManager(_db, _db.threadRows);
  $$MessageRowsTableTableManager get messageRows =>
      $$MessageRowsTableTableManager(_db, _db.messageRows);
  $$SyncMetadataRowsTableTableManager get syncMetadataRows =>
      $$SyncMetadataRowsTableTableManager(_db, _db.syncMetadataRows);
  $$DraftRowsTableTableManager get draftRows =>
      $$DraftRowsTableTableManager(_db, _db.draftRows);
}
