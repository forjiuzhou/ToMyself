import 'package:flutter/foundation.dart';

import '../domain/file_archive.dart';
import '../domain/letter_repository.dart';
import 'thread_archive_encoder.dart';

enum FileArchiveStatus { idle, syncing, archived, unavailable, failed }

class FileArchiveState {
  const FileArchiveState({
    this.status = FileArchiveStatus.idle,
    this.location,
    this.displayPath,
    this.documentCount = 0,
    this.lastArchivedAt,
    this.error,
  });

  final FileArchiveStatus status;
  final FileArchiveLocation? location;
  final String? displayPath;
  final int documentCount;
  final DateTime? lastArchivedAt;
  final String? error;

  FileArchiveState copyWith({
    FileArchiveStatus? status,
    FileArchiveLocation? location,
    String? displayPath,
    int? documentCount,
    DateTime? lastArchivedAt,
    String? error,
  }) {
    return FileArchiveState(
      status: status ?? this.status,
      location: location ?? this.location,
      displayPath: displayPath ?? this.displayPath,
      documentCount: documentCount ?? this.documentCount,
      lastArchivedAt: lastArchivedAt ?? this.lastArchivedAt,
      error: error,
    );
  }
}

class FileArchiveCoordinator extends ChangeNotifier {
  FileArchiveCoordinator(
    this._repository,
    this._gateway, [
    this._encoder = const ThreadArchiveEncoder(),
  ]);

  final LetterRepository _repository;
  final FileArchiveGateway _gateway;
  final ThreadArchiveEncoder _encoder;

  FileArchiveState _state = const FileArchiveState();
  Future<void> _queue = Future<void>.value();

  FileArchiveState get state => _state;

  Future<void> syncAll() {
    return _enqueue(() async {
      final summaries = await _repository.watchThreads().first;
      final deletedSummaries = await _repository.watchDeletedThreads().first;
      final threadIds = {
        ...summaries.map((summary) => summary.id),
        ...deletedSummaries.map((summary) => summary.threadId),
      };
      final documents = <FileArchiveDocument>[];
      for (final threadId in threadIds) {
        final thread = await _repository.watchThread(threadId).first;
        if (thread != null) documents.addAll(_encoder.encodeThread(thread));
      }
      await _write(documents, replace: true);
    });
  }

  Future<void> syncThread(String threadId) {
    return _enqueue(() async {
      final thread = await _repository.watchThread(threadId).first;
      if (thread == null) return;
      await _write(_encoder.encodeThread(thread));
    });
  }

  Future<bool> chooseDirectory() async {
    try {
      final selected = await _gateway.chooseDirectory();
      if (selected) await syncAll();
      return selected;
    } catch (error) {
      _state = _state.copyWith(
        status: FileArchiveStatus.failed,
        error: error.toString(),
      );
      notifyListeners();
      return false;
    }
  }

  Future<void> _enqueue(Future<void> Function() operation) {
    final result = _queue.then((_) => operation());
    _queue = result.catchError((_) {});
    return result;
  }

  Future<void> _write(
    List<FileArchiveDocument> documents, {
    bool replace = false,
  }) async {
    _state = _state.copyWith(status: FileArchiveStatus.syncing, error: null);
    notifyListeners();
    try {
      final result = replace
          ? await _gateway.replaceDocuments(documents)
          : await _gateway.writeDocuments(documents);
      _state = FileArchiveState(
        status: result.location == FileArchiveLocation.unsupported
            ? FileArchiveStatus.unavailable
            : FileArchiveStatus.archived,
        location: result.location,
        displayPath: result.displayPath,
        documentCount: result.documentCount,
        lastArchivedAt: DateTime.now(),
      );
    } catch (error) {
      _state = _state.copyWith(
        status: FileArchiveStatus.failed,
        error: error.toString(),
      );
    }
    notifyListeners();
  }
}
