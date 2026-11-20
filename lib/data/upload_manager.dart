import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:net_disk/data/file_list_refresh.dart';
import 'package:net_disk/data/json_task_store.dart';
import 'package:net_disk/data/upload_service.dart';
import 'package:net_disk/models/transfer_task.dart';
import 'package:net_disk/models/upload_task.dart';
import 'package:net_disk/utils/download_url.dart';

/// 应用内共享的上传任务管理：文件页启动任务，传输页监听状态。
/// 任务会写入应用支持目录下的 upload_tasks.json，下次启动恢复。
class UploadManager extends ChangeNotifier {
  UploadManager._();

  static final UploadManager instance = UploadManager._();

  final UploadService _service = UploadService();
  final List<UploadTask> _tasks = [];
  final JsonTaskStore<UploadTask> _store = JsonTaskStore<UploadTask>(
    fileName: 'upload_tasks.json',
    fromJson: UploadTask.fromJson,
  );

  List<UploadTask> get tasks => List.unmodifiable(_tasks);

  /// 缓存文件按创建时间升序保存；界面保持“最新任务在最上面”。
  Future<void> load() async {
    final loaded = await _store.load();
    if (loaded.isEmpty) {
      return;
    }

    _tasks
      ..clear()
      ..addAll(loaded.reversed);
    notifyListeners();

    // 上次处于 uploading 的任务已经被转成 failed，同步回文件。
    await _store.save(loaded);
  }

  /// [onFinished] 可选，上传结束后回调；文件页用它做成功/失败提示。
  Future<void> start({
    required String localPath,
    required String fileName,
    required String targetPath,
    ValueChanged<UploadTask>? onFinished,
  }) async {
    final task = UploadTask(
      localPath: localPath,
      fileName: fileName,
      targetPath: targetPath,
    );
    _tasks.insert(0, task);
    notifyListeners();
    await _persist();
    _run(task, onFinished);
  }

  Future<void> cancel(UploadTask task) async {
    if (task.status != TransferStatus.uploading) {
      return;
    }
    task.cancelToken.cancel('user canceled');
    task.status = TransferStatus.canceled;
    notifyListeners();
    await _persist();
  }

  Future<void> retry(UploadTask task) async {
    if (task.status != TransferStatus.failed) {
      return;
    }
    _tasks.remove(task);
    await start(
      localPath: task.localPath,
      fileName: task.fileName,
      targetPath: task.targetPath,
    );
  }

  /// 删除一条已结束的上传记录；上传中的任务需要先取消。
  Future<bool> delete(UploadTask task) async {
    if (task.status == TransferStatus.uploading) {
      return false;
    }
    _tasks.remove(task);
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> _run(
    UploadTask task,
    ValueChanged<UploadTask>? onFinished,
  ) async {
    try {
      final serverPath = await _service.upload(
        localPath: task.localPath,
        fileName: task.fileName,
        targetPath: task.targetPath,
        cancelToken: task.cancelToken,
        onProgress: (sent, total) {
          if (!task.cancelToken.isCancelled &&
              task.status == TransferStatus.uploading) {
            task.progress = total > 0 ? sent / total : null;
            notifyListeners();
          }
        },
      );

      if (task.cancelToken.isCancelled) {
        task.status = TransferStatus.canceled;
      } else {
        task.serverPath = serverPath;
        task.progress = 1;
        task.status = TransferStatus.success;
      }
    } on UploadException catch (e) {
      if (task.cancelToken.isCancelled) {
        task.status = TransferStatus.canceled;
      } else {
        task.status = TransferStatus.failed;
        task.error = e.message;
      }
    } catch (_) {
      task.status = TransferStatus.failed;
      task.error = '上传失败，请重试';
    }

    notifyListeners();
    await _persist();

    if (task.status == TransferStatus.success) {
      FileListRefresh.instance.notifyChanged();
      await _copyDownloadUrl(task);
    }
    onFinished?.call(task);
  }

  /// 上传成功后自动复制文件下载直链，让传输文件便利程度不输某 2 字母应用
  /// Flutter 提供的 Clipboard 方法很好用
  Future<void> _copyDownloadUrl(UploadTask task) async {
    final serverPath = task.serverPath;
    if (serverPath == null || serverPath.isEmpty) {
      return;
    }

    final url = buildDownloadUrl(serverPath);

    try {
      await Clipboard.setData(ClipboardData(text: url));
    } catch (_) {
      // 剪贴板复制失败不影响上传成功。
    }
  }

  /// 手动清 FilePicker 史一般的缓存
  /// 返回 false：还有任务在上传（它正在读的本地文件可能就是缓存里的那份），
  /// 或清理本身失败（私有目录有权限，一般不太可能）；两种情况都可以稍后再试。
  Future<bool> clearUploadCache() async {
    if (_tasks.any((t) => t.status == TransferStatus.uploading)) {
      return false;
    }
    try {
      await FilePicker.clearTemporaryFiles();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _persist() => _store.save(_tasks);
}
