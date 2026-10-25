import 'package:flutter/material.dart';

import 'package:net_disk/pages/file_list_page.dart';

/// 应用根组件：只负责全局配置（应用名、主题、首页入口）。
class NetDiskApp extends StatelessWidget {
  const NetDiskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NetDisk',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const FileListPage(),
    );
  }
}