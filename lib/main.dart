import 'dart:async';

import 'package:flutter/material.dart';

import 'package:net_disk/app.dart';
import 'package:net_disk/data/download_manager.dart';
import 'package:net_disk/data/shared_file_intake.dart';
import 'package:net_disk/data/upload_manager.dart';
import 'package:net_disk/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 先读出主题偏好，避免首帧先亮后暗。
  await ThemeController.instance.load();

  // 先构建 ui 再接受分享的文件
  runApp(const NetDiskApp());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_initializeAfterFirstFrame());
  });
}

Future<void> _initializeAfterFirstFrame() async {
  try {
    // 异步加载两个小 json，完成后由 ChangeNotifier 刷新传输页。
    await Future.wait([
      DownloadManager.instance.load(),
      UploadManager.instance.load(),
    ]);
  } catch (_) {
    // 缓存读取失败不阻塞 UI。
  }

  try {
    // 放在 load 之后：避免分享任务先插入、随后被 load 清空覆盖。
    await SharedFileIntake.initialize();
  } catch (_) {
    // 分享接收失败不应影响 App 使用。
  }
}
