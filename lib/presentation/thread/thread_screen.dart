import 'package:flutter/material.dart';

import '../../application/file_archive_coordinator.dart';
import '../../application/mail_sync_coordinator.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/letter_repository.dart';
import '../../domain/models.dart';
import '../../domain/thread_path.dart';
import '../formatters.dart';
import '../widgets/constrained_page.dart';
import '../widgets/message_sync_status.dart';
import 'context_writing_screen.dart';

class ThreadScreen extends StatelessWidget {
  const ThreadScreen({
    super.key,
    required this.repository,
    required this.threadId,
    this.syncCoordinator,
    this.fileArchiveCoordinator,
  });

  final LetterRepository repository;
  final String threadId;
  final MailSyncCoordinator? syncCoordinator;
  final FileArchiveCoordinator? fileArchiveCoordinator;

  Future<void> _openWriting(BuildContext context, LetterMessage message) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ContextWritingScreen(
          repository: repository,
          threadId: threadId,
          parentMessageId: message.id,
          syncCoordinator: syncCoordinator,
          fileArchiveCoordinator: fileArchiveCoordinator,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<LetterThread?>(
      stream: repository.watchThread(threadId),
      builder: (context, snapshot) {
        final thread = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              thread?.subject ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: thread == null
              ? snapshot.hasError
                    ? const Center(child: Text('这组信件暂时无法读取'))
                    : const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                        itemCount: thread.messages.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final message = thread.messages[index];
                          final path = pathToMessage(thread, message.id);
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 720),
                              child: _MessageBlock(
                                message: message,
                                parent: parentOf(thread, message),
                                ancestorCount: path.length - 1,
                                onOpenContext: () =>
                                    _openWriting(context, message),
                                onContinue: () =>
                                    _openWriting(context, message),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    _ContinueBar(
                      onTap: () => _openWriting(context, thread.messages.last),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _MessageBlock extends StatelessWidget {
  const _MessageBlock({
    required this.message,
    required this.parent,
    required this.ancestorCount,
    required this.onOpenContext,
    required this.onContinue,
  });

  final LetterMessage message;
  final LetterMessage? parent;
  final int ancestorCount;
  final VoidCallback onOpenContext;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(left: BorderSide(color: AppColors.primary, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 10, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatMessageDate(message.createdAt),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.mutedInk,
                    ),
                  ),
                ),
                MessageSyncStatus(message: message),
                const SizedBox(width: 2),
                IconButton(
                  onPressed: onContinue,
                  tooltip: '从这里续写',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
              ],
            ),
            if (parent != null) ...[
              const SizedBox(height: 5),
              InkWell(
                onTap: onOpenContext,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.subdirectory_arrow_right,
                        size: 17,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          '接着 ${formatRelativeDate(parent!.createdAt)} 写',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: AppColors.primary),
                        ),
                      ),
                      Text(
                        '上文 $ancestorCount 封',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: AppColors.primary),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right,
                        size: 19,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 11),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SelectableText(
                message.body,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueBar extends StatelessWidget {
  const _ContinueBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: ConstrainedPage(
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 58,
                child: Row(
                  children: [
                    const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        '接着最新一封写……',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.mutedInk,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.mutedInk),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
