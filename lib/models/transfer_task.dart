import 'package:dio/dio.dart';

/// 下载和上传共用的传输状态。
enum TransferStatus { uploading, downloading, success, failed, canceled }

/// 下载/上传任务的公共字段和缓存逻辑。
abstract class TransferTask {
  TransferTask({
    required this.fileName,
    DateTime? createdAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        status = TransferStatus.downloading;

  /// 从缓存恢复公共字段。
  /// 上次没完成的 downloading/uploading 无法续传，统一转为 failed。
  TransferTask.fromJson(Map<String, dynamic> json)
      : fileName = json['fileName'] as String,
        createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        status = _statusFromName(json['status'] as String?) {
    error = json['error'] as String?;

    if (isRunning) {
      status = TransferStatus.failed;
      error ??= '上次传输未完成';
    } else {
      progress = status == TransferStatus.success ? 1 : null;
    }
  }

  final String fileName;
  final DateTime createdAt;
  final CancelToken cancelToken = CancelToken();

  TransferStatus status;
  double? progress;
  String? error;

  bool get isRunning =>
      status == TransferStatus.downloading ||
      status == TransferStatus.uploading;

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'status': status.name,
      'error': error,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  static TransferStatus _statusFromName(String? name) {
    switch (name) {
      case 'downloading':
        return TransferStatus.downloading;
      case 'uploading':
        return TransferStatus.uploading;
      case 'success':
        return TransferStatus.success;
      case 'failed':
        return TransferStatus.failed;
      case 'canceled':
        return TransferStatus.canceled;
      default:
        return TransferStatus.failed;
    }
  }
}
