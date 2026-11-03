import 'package:flutter/foundation.dart';

import 'package:net_disk/data/download_service.dart';
import 'package:net_disk/data/json_task_store.dart';
import 'package:net_disk/models/download_task.dart';
import 'package:net_disk/models/transfer_task.dart';

/// 应用内共享的下载任务管理：文件页启动任务，传输页监听任务状态
/// 任务会写入应用支持目录下的 download_tasks.json，下次启动恢复
class DownloadManager extends ChangeNotifier {
  DownloadManager._();

  /// 整个程序运行中，只能通过 [DownloadManager.instance] 访问唯一一个任务列表
  static final DownloadManager instance = DownloadManager._();

  final DownloadService _service = DownloadService();
  final List<DownloadTask> _tasks = [];
  final JsonTaskStore<DownloadTask> _store = JsonTaskStore<DownloadTask>(
    fileName: 'download_tasks.json',
    fromJson: DownloadTask.fromJson,
  );

  List<DownloadTask> get tasks => List.unmodifiable(_tasks);

  /// 缓存文件按创建时间升序保存；界面保持“最新任务在最上面”
  Future<void> load() async {
    final loaded = await _store.load();
    if (loaded.isEmpty) {
      return;
    }

    _tasks
      ..clear()
      ..addAll(loaded.reversed);
    notifyListeners();

    // 上次处于 downloading 的任务已经被转成 failed，同步回文件
    await _store.save(loaded);
  }

  /// 返回 false 表示同一路径已经在下载，没有重复创建任务
  /// [isFolder] 为 true 时创建文件夹打包下载任务
  Future<bool> start({
    required String remotePath,
    required String fileName,
    bool isFolder = false,
  }) async {
    final alreadyDownloading = _tasks.any(
      (task) =>
          task.remotePath == remotePath &&
          task.status == TransferStatus.downloading,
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
    await _persist();
    _run(task);
    return true;
  }

  // 取消下载
  Future<void> cancel(DownloadTask task) async {
    if (task.status != TransferStatus.downloading) {
      return;
    }
    task.cancelToken.cancel('user canceled');
    task.status = TransferStatus.canceled;
    notifyListeners();
    await _persist();
  }

  /// 重试
  Future<void> retry(DownloadTask task) async {
    if (task.status != TransferStatus.failed) {
      return;
    }
    _tasks.remove(task);
    final started = await start(
      remotePath: task.remotePath,
      fileName: task.fileName,
      isFolder: task.isFolder,
    );
    if (!started) {
      await _persist();
    }
  }

  /// 长按删除一条已结束的下载记录。下载中的任务需要先取消
  Future<bool> delete(DownloadTask task) async {
    if (task.status == TransferStatus.downloading) {
      return false;
    }

    _tasks.remove(task);
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> _run(DownloadTask task) async {
    try {
      await _service.download(
        remotePath: task.remotePath,
        fileName: task.fileName,
        isFolder: task.isFolder,
        cancelToken: task.cancelToken,
        onProgress: (received, total) {
          if (!task.cancelToken.isCancelled &&
              task.status == TransferStatus.downloading) {
            task.progress = total > 0 ? received / total : null;
            notifyListeners();
          }
        },
      );

      if (task.cancelToken.isCancelled) {
        task.status = TransferStatus.canceled;
      } else {
        task.progress = 1;
        task.status = TransferStatus.success;
      }
    } on DownloadException catch (e) {
      if (task.cancelToken.isCancelled) {
        task.status = TransferStatus.canceled;
      } else {
        task.status = TransferStatus.failed;
        task.error = e.message;
      }
    } catch (_) {
      task.status = TransferStatus.failed;
      task.error = '下载失败，请重试';
    }

    notifyListeners();
    await _persist();
  }

  Future<void> _persist() => _store.save(_tasks);
}
