import 'package:flutter/material.dart';

import '../../application/file_archive_coordinator.dart';
import '../../application/mail_sync_coordinator.dart';
import '../../core/theme/app_theme.dart';
import '../../data/remote/google_gmail_session.dart';
import '../../domain/file_archive.dart';
import '../../domain/letter_repository.dart';
import '../../domain/models.dart';
import '../widgets/constrained_page.dart';
import 'recently_deleted_screen.dart';

class StorageScreen extends StatefulWidget {
  const StorageScreen({
    super.key,
    required this.repository,
    required this.session,
    required this.syncCoordinator,
    this.fileArchiveCoordinator,
  });

  final LetterRepository repository;
  final GoogleGmailSession session;
  final MailSyncCoordinator syncCoordinator;
  final FileArchiveCoordinator? fileArchiveCoordinator;

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  bool _working = false;
  String? _notice;

  Future<void> _connect() async {
    if (_working) return;
    setState(() {
      _working = true;
      _notice = null;
    });
    await widget.session.connect();
    if (widget.session.value.isConnected) {
      final result = await widget.syncCoordinator.pushPending();
      _notice = _syncNotice(result);
    }
    if (mounted) setState(() => _working = false);
  }

  Future<void> _sync() async {
    if (_working) return;
    setState(() {
      _working = true;
      _notice = null;
    });
    final result = await widget.syncCoordinator.pushPending();
    if (mounted) {
      setState(() {
        _working = false;
        _notice = _syncNotice(result);
      });
    }
  }

  static String _syncNotice(MailSyncResult result) {
    if (result.syncedCount > 0) return '已存入 ${result.syncedCount} 封信';
    if (result.mutatedCount > 0) return '已同步 ${result.mutatedCount} 项更改';
    return '已经是最新状态';
  }

  Future<void> _signOut() async {
    if (_working) return;
    setState(() {
      _working = true;
      _notice = null;
    });
    await widget.session.signOut();
    if (mounted) setState(() => _working = false);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          widget.session,
          if (widget.fileArchiveCoordinator != null)
            widget.fileArchiveCoordinator!,
        ]),
        builder: (context, _) {
          final state = widget.session.value;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: ConstrainedPage(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 28),
                    child: Text(
                      '云端存储',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
              ),
              if (widget.fileArchiveCoordinator != null) ...[
                SliverToBoxAdapter(
                  child: ConstrainedPage(
                    child: _FileArchiveStatus(
                      state: widget.fileArchiveCoordinator!.state,
                      onSync: widget.fileArchiveCoordinator!.syncAll,
                      onChooseDirectory:
                          widget.fileArchiveCoordinator!.chooseDirectory,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 30)),
              ],
              SliverToBoxAdapter(
                child: ConstrainedPage(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    decoration: const BoxDecoration(
                      border: Border.symmetric(
                        horizontal: BorderSide(color: AppColors.line),
                      ),
                    ),
                    child: _StorageStatus(
                      state: state,
                      working: _working,
                      notice: _notice,
                      onConnect: _connect,
                      onSync: _sync,
                      onSignOut: _signOut,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 18)),
              SliverToBoxAdapter(
                child: ConstrainedPage(
                  child: StreamBuilder<List<DeletedThreadSummary>>(
                    stream: widget.repository.watchDeletedThreads(),
                    builder: (context, snapshot) {
                      final count =
                          snapshot.data?.fold<int>(
                            0,
                            (total, item) => total + item.messageCount,
                          ) ??
                          0;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.delete_outline),
                        title: const Text('最近删除'),
                        subtitle: count == 0 ? null : Text('$count 封信'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => RecentlyDeletedScreen(
                              repository: widget.repository,
                              syncCoordinator: widget.syncCoordinator,
                              fileArchiveCoordinator:
                                  widget.fileArchiveCoordinator,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StorageStatus extends StatelessWidget {
  const _StorageStatus({
    required this.state,
    required this.working,
    required this.notice,
    required this.onConnect,
    required this.onSync,
    required this.onSignOut,
  });

  final GmailSessionState state;
  final bool working;
  final String? notice;
  final VoidCallback onConnect;
  final VoidCallback onSync;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final connected = state.isConnected;
    final needsConfiguration =
        state.status == GmailSessionStatus.configurationError;
    final connecting =
        state.status == GmailSessionStatus.initializing ||
        state.status == GmailSessionStatus.connecting ||
        working;
    final title = switch (state.status) {
      GmailSessionStatus.connected => '已连接 Gmail',
      GmailSessionStatus.needsAuthorization => '需要继续授权',
      GmailSessionStatus.configurationError => 'Gmail 尚不可用',
      GmailSessionStatus.error => '连接遇到问题',
      GmailSessionStatus.initializing => '正在检查 Gmail',
      GmailSessionStatus.connecting => '正在连接 Gmail',
      GmailSessionStatus.signedOut => '尚未连接 Gmail',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: connected
                    ? const Color(0xFFDCECE8)
                    : const Color(0xFFEEF0EF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                connected ? Icons.cloud_done_outlined : Icons.cloud_outlined,
                color: connected ? AppColors.primary : AppColors.mutedInk,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(
                    connected
                        ? state.email ?? ''
                        : needsConfiguration
                        ? 'Google 登录配置尚未完成'
                        : '尚未连接 Gmail',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
                  ),
                ],
              ),
            ),
            if (connecting)
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
        const SizedBox(height: 24),
        if (connected) ...[
          FilledButton.icon(
            onPressed: connecting ? null : onSync,
            icon: const Icon(Icons.sync),
            label: const Text('立即同步'),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: connecting ? null : onSignOut,
            icon: const Icon(Icons.link_off),
            label: const Text('断开连接'),
          ),
        ] else
          FilledButton.icon(
            onPressed: connecting || needsConfiguration ? null : onConnect,
            icon: const Icon(Icons.link),
            label: Text(
              state.status == GmailSessionStatus.needsAuthorization
                  ? '继续授权'
                  : '连接 Gmail',
            ),
          ),
        if (notice != null) ...[
          const SizedBox(height: 12),
          Text(
            notice!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.primary),
          ),
        ],
      ],
    );
  }
}

class _FileArchiveStatus extends StatelessWidget {
  const _FileArchiveStatus({
    required this.state,
    required this.onSync,
    required this.onChooseDirectory,
  });

  final FileArchiveState state;
  final Future<void> Function() onSync;
  final Future<bool> Function() onChooseDirectory;

  @override
  Widget build(BuildContext context) {
    final syncing = state.status == FileArchiveStatus.syncing;
    final location = state.location;
    final (title, subtitle, icon, color) = switch (state.status) {
      FileArchiveStatus.archived
          when location == FileArchiveLocation.iCloudDrive =>
        (
          '已保存到 iCloud Drive',
          state.displayPath ?? 'iCloud Drive/ToMyself',
          Icons.cloud_done_outlined,
          AppColors.primary,
        ),
      FileArchiveStatus.archived
          when location == FileArchiveLocation.selectedFolder =>
        (
          '已保存到所选文件夹',
          state.displayPath ?? '文件/ToMyself',
          Icons.folder_shared_outlined,
          AppColors.primary,
        ),
      FileArchiveStatus.archived => (
        '已保存到这台 iPhone',
        state.displayPath ?? '我的 iPhone/ToMyself',
        Icons.folder_outlined,
        AppColors.warm,
      ),
      FileArchiveStatus.syncing => (
        '正在整理文件',
        state.displayPath ?? 'ToMyself',
        Icons.cloud_sync_outlined,
        AppColors.primary,
      ),
      FileArchiveStatus.unavailable => (
        '文件归档在 iPhone 上可用',
        '当前平台不支持 Files 归档',
        Icons.folder_off_outlined,
        AppColors.mutedInk,
      ),
      FileArchiveStatus.failed => (
        '文件归档遇到问题',
        '本地记录没有受到影响',
        Icons.error_outline,
        AppColors.warm,
      ),
      FileArchiveStatus.idle => (
        '正在准备文件归档',
        'ToMyself',
        Icons.folder_outlined,
        AppColors.mutedInk,
      ),
    };
    final needsDirectory =
        location == null ||
        location == FileArchiveLocation.onDevice ||
        state.status == FileArchiveStatus.failed;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: const BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '文件归档',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: AppColors.mutedInk),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF0EF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              if (syncing)
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          if (state.status != FileArchiveStatus.unavailable) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: syncing
                  ? null
                  : needsDirectory
                  ? onChooseDirectory
                  : onSync,
              icon: Icon(
                needsDirectory ? Icons.create_new_folder_outlined : Icons.sync,
              ),
              label: Text(needsDirectory ? '选择 iCloud 文件夹' : '立即归档'),
            ),
            if (!needsDirectory) ...[
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: syncing ? null : onChooseDirectory,
                icon: const Icon(Icons.drive_file_move_outline),
                label: const Text('更换文件夹'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
