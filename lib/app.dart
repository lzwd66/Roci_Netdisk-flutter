import 'package:flutter/material.dart';

import 'package:net_disk/pages/main_shell.dart';

/// 应用根组件：只负责全局配置（应用名、主题、首页入口）。
class NetDiskApp extends StatelessWidget {
  const NetDiskApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xff325799),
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
      home: const MainShell(),
    );
  }
}