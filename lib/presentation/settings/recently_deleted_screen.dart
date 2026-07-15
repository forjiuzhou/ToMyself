import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/file_archive_coordinator.dart';
import '../../application/mail_sync_coordinator.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/letter_repository.dart';
import '../../domain/models.dart';
import '../formatters.dart';

class RecentlyDeletedScreen extends StatelessWidget {
  const RecentlyDeletedScreen({
    super.key,
    required this.repository,
    required this.syncCoordinator,
    this.fileArchiveCoordinator,
  });

  final LetterRepository repository;
  final MailSyncCoordinator syncCoordinator;
  final FileArchiveCoordinator? fileArchiveCoordinator;

  Future<void> _restore(
    BuildContext context,
    DeletedThreadSummary summary,
  ) async {
    await repository.restoreDeletedThread(summary.threadId);
    final archive = fileArchiveCoordinator;
    if (archive != null) unawaited(archive.syncAll());
    unawaited(syncCoordinator.pushPending());
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('已恢复'), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('最近删除')),
      body: StreamBuilder<List<DeletedThreadSummary>>(
        stream: repository.watchDeletedThreads(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('最近删除暂时无法读取'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(child: Text('没有最近删除的信'));
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.subject,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ),
                                  Text(
                                    formatRelativeDate(item.deletedAt),
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: AppColors.mutedInk),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.preview.replaceAll('\n', ' '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.mutedInk),
                              ),
                              if (item.messageCount > 1) ...[
                                const SizedBox(height: 5),
                                Text(
                                  '${item.messageCount} 封信',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: AppColors.mutedInk),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => unawaited(_restore(context, item)),
                          tooltip: '恢复',
                          icon: const Icon(Icons.restore),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
