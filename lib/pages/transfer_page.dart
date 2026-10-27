import 'package:flutter/material.dart';

/// 上传/下载任务页：一个页面，用两个 tab 切换。
/// 目前只有空状态，后续分别接入下载任务和上传任务列表。
class TransferPage extends StatelessWidget {
  const TransferPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('File ⇄ Transfer'),
          bottom: const TabBar(
            tabs: [
              Tab(text: '下载'),
              Tab(text: '上传'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _EmptyTaskView(
              icon: Icons.download_outlined,
              text: '暂无下载任务',
            ),
            _EmptyTaskView(
              icon: Icons.upload_outlined,
              text: '暂无上传任务',
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTaskView extends StatelessWidget {
  const _EmptyTaskView({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
