import 'package:net_disk/models/transfer_task.dart';

/// 下载任务：在公共传输字段上增加远端路径、文件夹标记和本地保存路径。
class DownloadTask extends TransferTask {
  DownloadTask({
    required this.remotePath,
    required super.fileName,
    this.isFolder = false,
    super.createdAt,
  });

  DownloadTask.fromJson(Map<String, dynamic> json)
      : remotePath = json['remotePath'] as String,
        isFolder = json['isFolder'] as bool? ?? false,
        super.fromJson(json) {
    savedPath = json['savedPath'] as String?;
  }

  final String remotePath;
  final bool isFolder;

  /// 下载完成后的本地路径。
  String? savedPath;

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'remotePath': remotePath,
      'isFolder': isFolder,
      'savedPath': savedPath,
    };
  }
}
