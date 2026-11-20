import 'package:flutter/material.dart';

import 'package:net_disk/data/download_manager.dart';
import 'package:net_disk/data/upload_manager.dart';
import 'package:net_disk/models/download_task.dart';
import 'package:net_disk/models/transfer_task.dart';
import 'package:net_disk/models/upload_task.dart';
import 'package:net_disk/utils/icons.dart';
import 'package:net_disk/widgets/transfer_task_list.dart';
import 'package:net_disk/widgets/transfer_task_tile.dart';

/// 上传/下载任务页：两个 tab 分别显示下载任务和上传任务。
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
            _UploadList(),
          ],
        ),
      ),
    );
  }
}

class _DownloadList extends StatelessWidget {
  const _DownloadList();

  @override
  Widget build(BuildContext context) {
    return TransferTaskList<DownloadTask>(
      listenable: DownloadManager.instance,
      tasks: () => DownloadManager.instance.tasks,
      emptyIcon: Icons.download_outlined,
      emptyText: '暂无下载任务',
      itemBuilder: (context, task) => _DownloadTaskTile(task: task),
    );
  }
}

class _DownloadTaskTile extends StatelessWidget {
  const _DownloadTaskTile({required this.task});

  final DownloadTask task;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TransferTaskTile(
      fileName: task.fileName,
      subtitle: _subtitleFor(task),
      leading: TransferStatusIcon(status: task.status),
      showProgress: task.status == TransferStatus.downloading,
      progress: task.progress,
      subtitleColor: task.status == TransferStatus.failed
          ? colorScheme.error
          : null,
      trailing: _trailingButton(),
      onLongPress: () {
        _deleteRecord(context);
      },
    );
  }

  Future<void> _deleteRecord(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final deleted = await DownloadManager.instance.delete(task);
    if (!messenger.mounted) {
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(deleted ? '已删除下载记录' : '下载进行中，无法删除'),
      ),
    );
  }

  Widget? _trailingButton() {
    if (task.status == TransferStatus.downloading) {
      return IconButton(
        onPressed: () => DownloadManager.instance.cancel(task),
        icon: const Icon(Icons.close),
        tooltip: '取消下载',
        visualDensity: VisualDensity.compact,
      );
    }
    if (task.status == TransferStatus.failed) {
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
      case TransferStatus.downloading:
        return task.progress == null
            ? '下载中...'
            : '下载中 ${(task.progress! * 100).toStringAsFixed(0)}%';
      case TransferStatus.success:
        return '已保存到 Download';
      case TransferStatus.failed:
        return task.error ?? '下载失败';
      case TransferStatus.canceled:
        return '已取消';
      case TransferStatus.uploading:
        return '';
    }
  }
}

class _UploadList extends StatelessWidget {
  const _UploadList();

  @override
  Widget build(BuildContext context) {
    return TransferTaskList<UploadTask>(
      listenable: UploadManager.instance,
      tasks: () => UploadManager.instance.tasks,
      emptyIcon: Icons.upload_outlined,
      emptyText: '暂无上传任务',
      itemBuilder: (context, task) => _UploadTaskTile(task: task),
    );
  }
}

class _UploadTaskTile extends StatelessWidget {
  const _UploadTaskTile({required this.task});

  final UploadTask task;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TransferTaskTile(
      fileName: task.fileName,
      subtitle: _subtitleFor(task),
      leading: TransferStatusIcon(status: task.status),
      showProgress: task.status == TransferStatus.uploading,
      progress: task.progress,
      subtitleColor: task.status == TransferStatus.failed
          ? colorScheme.error
          : null,
      trailing: _trailingButton(),
      onLongPress: () {
        _deleteRecord(context);
      },
    );
  }

  Future<void> _deleteRecord(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final deleted = await UploadManager.instance.delete(task);
    if (!messenger.mounted) {
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(deleted ? '已删除上传记录' : '上传进行中，无法删除'),
      ),
    );
  }

  Widget? _trailingButton() {
    if (task.status == TransferStatus.uploading) {
      return IconButton(
        onPressed: () => UploadManager.instance.cancel(task),
        icon: const Icon(Icons.close),
        tooltip: '取消上传',
        visualDensity: VisualDensity.compact,
      );
    }
    if (task.status == TransferStatus.failed) {
      return IconButton(
        onPressed: () => UploadManager.instance.retry(task),
        icon: const Icon(Icons.refresh),
        tooltip: '重试',
        visualDensity: VisualDensity.compact,
      );
    }
    return null;
  }

  static String _subtitleFor(UploadTask task) {
    switch (task.status) {
      case TransferStatus.uploading:
        return task.progress == null
            ? '上传中...'
            : '上传中 ${(task.progress! * 100).toStringAsFixed(0)}%';
      case TransferStatus.success:
        return '已上传：${task.serverPath ?? task.fileName}';
      case TransferStatus.failed:
        return task.error ?? '上传失败';
      case TransferStatus.canceled:
        return '已取消';
      case TransferStatus.downloading:
        return '';
    }
  }
}
