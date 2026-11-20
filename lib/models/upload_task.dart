import 'package:net_disk/models/transfer_task.dart';

/// 上传任务：在公共传输字段上增加本地路径、目标目录和服务端相对路径。
class UploadTask extends TransferTask {
  UploadTask({
    required this.localPath,
    required this.targetPath,
    required super.fileName,
    super.createdAt,
  }) {
    status = TransferStatus.uploading;
  }

  UploadTask.fromJson(Map<String, dynamic> json)
      : localPath = json['localPath'] as String,
        targetPath = json['targetPath'] as String,
        super.fromJson(json) {
    // 缓存使用服务端给的 serverPath
    final serverPath = json['serverPath'] as String?;
  }

  final String localPath;
  final String targetPath;

  /// 服务端最终保存位置，相对于共享根目录
  /// 例如 `docs/Xter fusion.txt`
  String? serverPath;

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'localPath': localPath,
      'targetPath': targetPath,
      'serverPath': serverPath,
    };
  }
}
