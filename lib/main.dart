import 'package:flutter/material.dart';

import 'package:net_disk/app.dart';
import 'package:net_disk/data/download_manager.dart';
import 'package:net_disk/data/upload_manager.dart';

Future<void> main() async {
  /// 加载下载/上传传输列表
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    DownloadManager.instance.load(),
    UploadManager.instance.load(),
  ]);
  runApp(const NetDiskApp());
}
