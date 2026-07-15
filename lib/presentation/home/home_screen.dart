import 'dart:async';

import 'package:flutter/material.dart';

import '../../application/file_archive_coordinator.dart';
import '../../application/mail_sync_coordinator.dart';
import '../../core/theme/app_theme.dart';
import '../../data/remote/google_gmail_session.dart';
import '../../domain/letter_repository.dart';
import '../../domain/models.dart';
import '../compose/compose_screen.dart';
import '../search/search_screen.dart';
import '../settings/storage_screen.dart';
import '../thread/thread_screen.dart';
import '../widgets/constrained_page.dart';
import '../widgets/thread_list_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    this.gmailSession,
    this.syncCoordinator,
    this.fileArchiveCoordinator,
  });

  final LetterRepository repository;
  final GoogleGmailSession? gmailSession;
  final MailSyncCoordinator? syncCoordinator;
  final FileArchiveCoordinator? fileArchiveCoordinator;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_purgeExpiredDeleted());
    final fileArchiveCoordinator = widget.fileArchiveCoordinator;
    if (fileArchiveCoordinator != null) {
      unawaited(fileArchiveCoordinator.syncAll());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final syncCoordinator = widget.syncCoordinator;
      if (syncCoordinator != null) {
        unawaited(syncCoordinator.pushPending());
      }
      final fileArchiveCoordinator = widget.fileArchiveCoordinator;
      if (fileArchiveCoordinator != null) {
        unawaited(fileArchiveCoordinator.syncAll());
      }
    }
  }

  Future<void> _writeLetter() async {
    final threadId = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ComposeScreen(
          repository: widget.repository,
          syncCoordinator: widget.syncCoordinator,
          fileArchiveCoordinator: widget.fileArchiveCoordinator,
        ),
      ),
    );
    if (!mounted || threadId == null) return;
    unawaited(_openThread(threadId));
  }

  Future<void> _openThread(String threadId) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ThreadScreen(
          repository: widget.repository,
          threadId: threadId,
          syncCoordinator: widget.syncCoordinator,
          fileArchiveCoordinator: widget.fileArchiveCoordinator,
        ),
      ),
    );
  }

  Future<void> _purgeExpiredDeleted() async {
    await widget.repository.purgeDeletedBefore(
      DateTime.now().subtract(const Duration(days: 30)),
    );
    final archive = widget.fileArchiveCoordinator;
    if (archive != null) unawaited(archive.syncAll());
  }

  Future<void> _deleteThread(String threadId) async {
    await widget.repository.deleteThread(threadId);
    final archive = widget.fileArchiveCoordinator;
    if (archive != null) unawaited(archive.syncAll());
    final sync = widget.syncCoordinator;
    if (sync != null) unawaited(sync.pushPending());
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('已移到最近删除'),
        action: SnackBarAction(
          label: '撤销',
          onPressed: () async {
            await widget.repository.restoreDeletedThread(threadId);
            final archive = widget.fileArchiveCoordinator;
            if (archive != null) unawaited(archive.syncAll());
            final sync = widget.syncCoordinator;
            if (sync != null) unawaited(sync.pushPending());
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _LettersHome(
            repository: widget.repository,
            onOpenThread: _openThread,
            onDeleteThread: _deleteThread,
            onWrite: _writeLetter,
          ),
          SearchScreen(
            repository: widget.repository,
            onOpenThread: _openThread,
          ),
          if (widget.gmailSession != null && widget.syncCoordinator != null)
            StorageScreen(
              repository: widget.repository,
              session: widget.gmailSession!,
              syncCoordinator: widget.syncCoordinator!,
              fileArchiveCoordinator: widget.fileArchiveCoordinator,
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.mail_outline),
            selectedIcon: Icon(Icons.mail),
            label: '信件',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search),
            selectedIcon: Icon(Icons.manage_search),
            label: '搜索',
          ),
          if (widget.gmailSession != null && widget.syncCoordinator != null)
            const NavigationDestination(
              icon: Icon(Icons.cloud_outlined),
              selectedIcon: Icon(Icons.cloud),
              label: '云端',
            ),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: _writeLetter,
              tooltip: '写新信',
              child: const Icon(Icons.edit_outlined),
            )
          : null,
    );
  }
}

class _LettersHome extends StatelessWidget {
  const _LettersHome({
    required this.repository,
    required this.onOpenThread,
    required this.onDeleteThread,
    required this.onWrite,
  });

  final LetterRepository repository;
  final Future<void> Function(String threadId) onOpenThread;
  final Future<void> Function(String threadId) onDeleteThread;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: StreamBuilder<List<ThreadSummary>>(
        stream: repository.watchThreads(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('信件暂时无法读取'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final threads = snapshot.data!;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: ConstrainedPage(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 22),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ToMyself',
                                style: Theme.of(context).textTheme.displaySmall,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _todayLabel(),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.mutedInk),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.warm,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (threads.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyLetters(onWrite: onWrite),
                )
              else ...[
                SliverToBoxAdapter(
                  child: ConstrainedPage(
                    child: Text(
                      '最近继续',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
                  sliver: SliverList.separated(
                    itemCount: threads.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final thread = threads[index];
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: Dismissible(
                            key: ValueKey(thread.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: AppColors.warm,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.white,
                              ),
                            ),
                            confirmDismiss: (_) => showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('删除整组信件？'),
                                content: Text(
                                  '${thread.messageCount} 封信会移到最近删除。',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, false),
                                    child: const Text('取消'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, true),
                                    child: const Text('删除'),
                                  ),
                                ],
                              ),
                            ),
                            onDismissed: (_) =>
                                unawaited(onDeleteThread(thread.id)),
                            child: ThreadListItem(
                              thread: thread,
                              onTap: () => onOpenThread(thread.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  static String _todayLabel() {
    final now = DateTime.now();
    return '${now.year}年${now.month}月${now.day}日';
  }
}

class _EmptyLetters extends StatelessWidget {
  const _EmptyLetters({required this.onWrite});

  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    return ConstrainedPage(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 80),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7EFEC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.mail_outline,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
              const SizedBox(height: 20),
              Text('还没有信', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onWrite,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('写下第一封'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
