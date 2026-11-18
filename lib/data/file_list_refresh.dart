import 'package:flutter/foundation.dart';

/// 服务端文件发生变化后，通知所有仍挂载的文件列表刷新。
///
/// 上传成功时由 UploadManager 触发；以后新增删除/重命名等写操作也走这里。
class FileListRefresh extends ChangeNotifier {
  FileListRefresh._();

  static final FileListRefresh instance = FileListRefresh._();

  void notifyChanged() {
    notifyListeners();
  }
}
