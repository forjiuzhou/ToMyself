import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tomyself/application/file_archive_coordinator.dart';
import 'package:tomyself/data/local/app_database.dart';
import 'package:tomyself/data/local/drift_letter_repository.dart';
import 'package:tomyself/domain/file_archive.dart';

void main() {
  late AppDatabase database;
  late DriftLetterRepository repository;
  late _FakeArchiveGateway gateway;
  late FileArchiveCoordinator coordinator;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftLetterRepository(database);
    gateway = _FakeArchiveGateway();
    coordinator = FileArchiveCoordinator(repository, gateway);
  });

  tearDown(() => repository.close());

  test(
    'archives every message in a thread and publishes its location',
    () async {
      final threadId = await repository.write(subject: '方向', body: '第一封');
      final root =
          (await repository.watchThread(threadId).first)!.messages.single;
      await repository.reply(
        threadId: threadId,
        parentMessageId: root.id,
        body: '第二封',
      );

      await coordinator.syncThread(threadId);

      expect(gateway.documents, hasLength(2));
      expect(coordinator.state.status, FileArchiveStatus.archived);
      expect(coordinator.state.location, FileArchiveLocation.iCloudDrive);
      expect(coordinator.state.displayPath, 'iCloud Drive/ToMyself');
    },
  );

  test('an empty archive still prepares the Files folder', () async {
    await coordinator.syncAll();

    expect(gateway.writeCount, 1);
    expect(gateway.documents, isEmpty);
    expect(coordinator.state.status, FileArchiveStatus.archived);
  });

  test('choosing a folder immediately archives existing messages', () async {
    await repository.write(subject: '方向', body: '第一封');

    final selected = await coordinator.chooseDirectory();

    expect(selected, isTrue);
    expect(gateway.writeCount, 1);
    expect(gateway.documents, hasLength(1));
  });

  test(
    'keeps a fully deleted thread in the recently deleted archive',
    () async {
      final threadId = await repository.write(subject: '方向', body: '第一封');
      await repository.deleteThread(threadId);

      await coordinator.syncAll();

      expect(gateway.documents, hasLength(1));
      expect(
        gateway.documents.single.relativePath,
        startsWith('Recently Deleted/'),
      );
    },
  );
}

class _FakeArchiveGateway implements FileArchiveGateway {
  List<FileArchiveDocument> documents = const [];
  int writeCount = 0;

  @override
  Future<bool> chooseDirectory() async => true;

  @override
  Future<FileArchiveWriteResult> writeDocuments(
    List<FileArchiveDocument> documents,
  ) async {
    writeCount += 1;
    this.documents = documents;
    return FileArchiveWriteResult(
      location: FileArchiveLocation.iCloudDrive,
      displayPath: 'iCloud Drive/ToMyself',
      documentCount: documents.length,
    );
  }

  @override
  Future<FileArchiveWriteResult> replaceDocuments(
    List<FileArchiveDocument> documents,
  ) => writeDocuments(documents);
}
