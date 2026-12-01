import 'package:flutter/material.dart';

import 'package:net_disk/pages/main_shell.dart';
import 'package:net_disk/theme/app_styles.dart';
import 'package:net_disk/theme/theme_controller.dart';

/// 应用根组件：只负责全局配置（应用名、主题、首页入口）。
class NetDiskApp extends StatelessWidget {
  const NetDiskApp({super.key});

  static ThemeData _buildTheme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;

    return ThemeData(
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppStyles.darkAppBar : scheme.inversePrimary,
        foregroundColor: scheme.onSurface,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(seedColor: AppStyles.seed);
    final darkScheme = ColorScheme.fromSeed(
      seedColor: AppStyles.seed,
      brightness: Brightness.dark,
    );

    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'NetDisk',
          theme: _buildTheme(lightScheme),
          darkTheme: _buildTheme(darkScheme),
          themeMode: ThemeController.instance.mode,
          home: const MainShell(),
        );
      },
    );
  }
}
