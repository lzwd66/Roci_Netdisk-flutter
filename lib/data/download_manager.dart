import 'package:flutter/foundation.dart';

import 'package:net_disk/data/download_service.dart';
import 'package:net_disk/models/download_task.dart';

/// 应用内共享的下载任务管理：文件页启动任务，传输页监听任务状态。
/// 任务只保存在内存中，应用重启后清空。
class DownloadManager extends ChangeNotifier {
  DownloadManager._();

  /// 创建 [DownloadManager] 单例，存入静态字段 [instance]，表示该对象属于类而不是另一个对象。
  /// 整个程序运行中，只能通过 [DownloadManager.instance] 访问唯一一个任务列表
  static final DownloadManager instance = DownloadManager._();

  final DownloadService _service = DownloadService();
  final List<DownloadTask> _tasks = [];

  List<DownloadTask> get tasks => List.unmodifiable(_tasks);

  /// 返回 false 表示同一路径已经在下载，没有重复创建任务。
  /// [isFolder] 为 true 时创建文件夹打包下载任务。
  bool start({
    required String remotePath,
    required String fileName,
    bool isFolder = false,
  }) {
    final alreadyDownloading = _tasks.any(
      (task) =>
          task.remotePath == remotePath &&
          task.status == DownloadStatus.downloading,
    );
    if (alreadyDownloading) {
      return false;
    }

    final task = DownloadTask(
      remotePath: remotePath,
      fileName: fileName,
      isFolder: isFolder,
    );
    _tasks.insert(0, task);
    notifyListeners();
    _run(task);
    return true;
  }

  // 取消下载
  void cancel(DownloadTask task) {
    // cancelled
    if (task.status != DownloadStatus.downloading) {
      return;
    }
    task.cancelToken.cancel('user canceled');
    task.status = DownloadStatus.canceled;
    notifyListeners();
  }

  /// 重试
  void retry(DownloadTask task) {
    if (task.status != DownloadStatus.failed) {
      return;
    }
    /// 移除任务列表
    _tasks.remove(task);
    start(
      remotePath: task.remotePath,
      fileName: task.fileName,
      isFolder: task.isFolder,
    );
  }

  /// 异步方法
  Future<void> _run(DownloadTask task) async {
    try {
      final path = await _service.download(
        remotePath: task.remotePath,
        fileName: task.fileName,
        isFolder: task.isFolder,
        cancelToken: task.cancelToken,
        onProgress: (received, total) {
          if (!task.cancelToken.isCancelled &&
              task.status == DownloadStatus.downloading) {
            task.progress = total > 0 ? received / total : null;
            notifyListeners();
          }
        },
      );

      if (task.cancelToken.isCancelled) {
        task.status = DownloadStatus.canceled;
      } else {
        task.savedPath = path;
        task.progress = 1;
        task.status = DownloadStatus.success;
      }
    } on DownloadException catch (e) {
      if (task.cancelToken.isCancelled) {
        task.status = DownloadStatus.canceled;
      } else {
        task.status = DownloadStatus.failed;
        task.error = e.message;
      }
    } catch (_) {
      task.status = DownloadStatus.failed;
      task.error = '下载失败，请重试';
    }

    notifyListeners();
  }
}
