import 'package:flutter/material.dart';

import 'package:net_disk/data/download_manager.dart';
import 'package:net_disk/models/download_task.dart';

import 'package:net_disk/utils/icons.dart';

/// 上传/下载任务页：下载 tab 显示内存中的下载任务，上传 tab 仍为空状态。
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
            _DownloadList(),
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

/// 无状态组件，只从 [DownloadTask] 中读取
class _DownloadList extends StatelessWidget {
  const _DownloadList();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DownloadManager.instance,
      builder: (context, _) {
        final tasks = DownloadManager.instance.tasks;
        if (tasks.isEmpty) {
          return const _EmptyTaskView(
            icon: Icons.download_outlined,
            text: '暂无下载任务',
          );
        }

        return ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (context, index) => _DownloadTaskTile(
            task: tasks[index],
          ),
        );
      },
    );
  }
}

class _DownloadTaskTile extends StatelessWidget {
  const _DownloadTaskTile({required this.task});

  final DownloadTask task;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            leading: DownloadStatusIcon(status: task.status),
            title: Text(
              task.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              _subtitleFor(task),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: task.status == DownloadStatus.failed
                    ? colorScheme.error
                    : colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: _trailingButton(),
          ),
        ),
        if (task.status == DownloadStatus.downloading)
          LinearProgressIndicator(value: task.progress),
      ],
    );
  }

  Widget? _trailingButton() {
    if (task.status == DownloadStatus.downloading) {
      return IconButton(
        onPressed: () => DownloadManager.instance.cancel(task),
        icon: const Icon(Icons.close),
        tooltip: '取消下载',
        visualDensity: VisualDensity.compact,
      );
    }
    if (task.status == DownloadStatus.failed) {
      return IconButton(
        onPressed: () => DownloadManager.instance.retry(task),
        icon: const Icon(Icons.refresh),
        tooltip: '重试',
        visualDensity: VisualDensity.compact,
      );
    }
    return null;
  }

  static String _subtitleFor(DownloadTask task) {
    switch (task.status) {
      case DownloadStatus.downloading:
        return task.progress == null
            ? '下载中...'
            : '下载中 ${(task.progress! * 100).toStringAsFixed(0)}%';
      case DownloadStatus.success:
        return '已保存到 Download';
      case DownloadStatus.failed:
        return task.error ?? '下载失败';
      case DownloadStatus.canceled:
        return '已取消';
    }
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
