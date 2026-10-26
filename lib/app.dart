import 'package:flutter/material.dart';

import 'package:net_disk/pages/file_list_page.dart';

/// 应用根组件：只负责全局配置（应用名、主题、首页入口）。
class NetDiskApp extends StatelessWidget {
  const NetDiskApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 由种子色生成整套 Material 3 配色。
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color.fromARGB(255, 0x32, 0x57, 0x99),
    );

    return MaterialApp(
      title: 'NetDisk',
      theme: ThemeData(
        colorScheme: colorScheme,
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.inversePrimary,
          foregroundColor: colorScheme.onSurface,
        ),
      ),
      home: const FileListPage(),
    );
  }
}