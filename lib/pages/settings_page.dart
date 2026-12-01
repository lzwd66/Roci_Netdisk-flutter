import 'package:flutter/material.dart';

import 'package:net_disk/theme/theme_controller.dart';

/// 设置页：主题切换等
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AnimatedBuilder(
            animation: ThemeController.instance,
            builder: (context, _) {
              final mode = ThemeController.instance.mode;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.dark_mode_outlined),
                    title: Text('外观'),
                    subtitle: Text('选择浅色、深色或跟随系统'),
                  ),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('跟随系统'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('浅色'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('深色'),
                      ),
                    ],
                    selected: {mode},
                    onSelectionChanged: (values) {
                      ThemeController.instance.setMode(values.first);
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
