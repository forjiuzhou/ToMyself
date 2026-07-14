import 'package:flutter/material.dart';

import '../../application/mail_sync_coordinator.dart';
import '../../core/theme/app_theme.dart';
import '../../data/remote/google_gmail_session.dart';
import '../widgets/constrained_page.dart';

class StorageScreen extends StatefulWidget {
  const StorageScreen({
    super.key,
    required this.session,
    required this.syncCoordinator,
  });

  final GoogleGmailSession session;
  final MailSyncCoordinator syncCoordinator;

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
      _notice = result.syncedCount == 0
          ? '已经是最新状态'
          : '已存入 ${result.syncedCount} 封信';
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
        _notice = result.syncedCount == 0
            ? '已经是最新状态'
            : '已存入 ${result.syncedCount} 封信';
      });
    }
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
        animation: widget.session,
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
                        : '信件目前只保存在这台设备',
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
