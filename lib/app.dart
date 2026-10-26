import 'package:flutter/material.dart';

import 'package:net_disk/pages/file_list_page.dart';

/// 应用根组件：只负责全局配置（应用名、主题、首页入口）。
class NetDiskApp extends StatelessWidget {
  const NetDiskApp({super.key});

  @override
  Widget build(BuildContext context) {
    final rociBasic = ColorScheme.fromSeed(
      seedColor: const Color.fromARGB(255, 0x32, 0x57, 0x99),
    );
    // ColorScheme roles:
    // primary: as description
    // onPrimary: texts on primary, contrast to primary
    // inversePrimary: inverted
    // surface: lighter
    // onSurface: like onPrimary

    return MaterialApp(
      title: 'NetDisk',
      theme: ThemeData(
        colorScheme: rociBasic,
        appBarTheme: AppBarTheme(
          backgroundColor: rociBasic.inversePrimary,
          foregroundColor: rociBasic.onSurface,
        ),
      ),
      home: const FileListPage(),
    );
  }
}