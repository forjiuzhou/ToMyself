import 'package:flutter/services.dart';

import '../../domain/file_archive.dart';

class PlatformFileArchiveGateway implements FileArchiveGateway {
  const PlatformFileArchiveGateway([
    this._channel = const MethodChannel('app.tomyself/file_archive'),
  ]);

  final MethodChannel _channel;

  @override
  Future<bool> chooseDirectory() async {
    try {
      return await _channel.invokeMethod<bool>('chooseDirectory') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<FileArchiveWriteResult> writeDocuments(
    List<FileArchiveDocument> documents,
  ) => _write('writeDocuments', documents);

  @override
  Future<FileArchiveWriteResult> replaceDocuments(
    List<FileArchiveDocument> documents,
  ) => _write('replaceDocuments', documents);

  Future<FileArchiveWriteResult> _write(
    String method,
    List<FileArchiveDocument> documents,
  ) async {
    try {
      final value = await _channel.invokeMethod<Object?>(method, {
        'documents': documents
            .map(
              (document) => {
                'relativePath': document.relativePath,
                'contents': document.contents,
              },
            )
            .toList(growable: false),
      });
      final result = Map<Object?, Object?>.from(value! as Map);
      final location = switch (result['location']) {
        'icloud' => FileArchiveLocation.iCloudDrive,
        'selected' => FileArchiveLocation.selectedFolder,
        'local' => FileArchiveLocation.onDevice,
        _ => FileArchiveLocation.unsupported,
      };
      return FileArchiveWriteResult(
        location: location,
        displayPath: result['displayPath'] as String? ?? '',
        documentCount: result['documentCount'] as int? ?? 0,
      );
    } on MissingPluginException {
      return const FileArchiveWriteResult(
        location: FileArchiveLocation.unsupported,
        displayPath: '',
        documentCount: 0,
      );
    }
  }
}
