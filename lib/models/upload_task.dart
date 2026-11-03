import 'package:net_disk/models/transfer_task.dart';

/// 上传任务：在公共传输字段上增加本地路径、目标目录和保存名。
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
    savedName = json['savedName'] as String?;
  }

  final String localPath;
  final String targetPath;

  /// 服务端实际保存名（可能带 (1) 后缀）。
  String? savedName;

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'localPath': localPath,
      'targetPath': targetPath,
      'savedName': savedName,
    };
  }
}
