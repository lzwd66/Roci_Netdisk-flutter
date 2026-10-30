// dio: 最强大最流行的 Dart HTTP 客户端库
import 'package:dio/dio.dart';

/// 下载任务的状态。
enum DownloadStatus { downloading, success, failed, canceled }

/// 一个下载任务的运行状态；字段由 DownloadManager 更新。
class DownloadTask {
  DownloadTask({
    required this.remotePath,
    required this.fileName,
    this.isFolder = false,
  });

  final String remotePath;
  final String fileName;

  /// 是否为文件夹打包下载（下载的是 zip）。
  final bool isFolder;
  // cancelToken： dio 提供的传输中的 http 请求的停止信号
  // 用法: 见 download_manager.dart
  final CancelToken cancelToken = CancelToken();

  DownloadStatus status = DownloadStatus.downloading;
  double? progress;
  /// 当前文件还存于 Android/data/ 下，后续解决权限问题后，可以把保存路径删了
  String? savedPath;
  String? error;
}
