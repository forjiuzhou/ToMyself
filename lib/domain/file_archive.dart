enum FileArchiveLocation { iCloudDrive, selectedFolder, onDevice, unsupported }

class FileArchiveDocument {
  const FileArchiveDocument({
    required this.relativePath,
    required this.contents,
  });

  final String relativePath;
  final String contents;
}

class FileArchiveWriteResult {
  const FileArchiveWriteResult({
    required this.location,
    required this.displayPath,
    required this.documentCount,
  });

  final FileArchiveLocation location;
  final String displayPath;
  final int documentCount;
}

abstract interface class FileArchiveGateway {
  Future<FileArchiveWriteResult> writeDocuments(
    List<FileArchiveDocument> documents,
  );

  Future<FileArchiveWriteResult> replaceDocuments(
    List<FileArchiveDocument> documents,
  );

  Future<bool> chooseDirectory();
}
