import 'package:flutter/services.dart';

import 'package:net_disk/data/upload_manager.dart';

/// 接收 Android 分享/打开文件后暂存到缓存的路径，并加入上传列表。
class SharedFileIntake {
  const SharedFileIntake._();

  static const MethodChannel _channel = MethodChannel('net_disk/share');

  static Future<void> initialize() async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'shareFiles') {
        await _uploadFiles(call.arguments);
      }
    });

    try {
      // 冷启动：领取 MainActivity 在 onCreate 里暂存的文件。
      await _uploadFiles(await _channel.invokeMethod<List<dynamic>>('ready'));
    } on MissingPluginException {
      // 非 Android 平台没有原生 channel。
    } on PlatformException {
      // 原生暂存读取失败不阻塞 App 启动。
    }
  }

  /// 冷启动和热启动最终都走这里，统一上传到根目录。
  static Future<void> _uploadFiles(dynamic raw) async {
    if (raw is! List) return;

    for (final item in raw) {
      if (item is! Map) continue;

      final path = item['path'];
      final name = item['name'];
      if (path is! String || path.isEmpty) continue;

      await UploadManager.instance.start(
        localPath: path,
        fileName: name is String && name.isNotEmpty ? name : 'shared',
        targetPath: '',
      );
    }
  }
}
