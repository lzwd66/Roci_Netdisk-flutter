import 'package:flutter/material.dart';

/// 设置空页面：具体功能后续 commits 实现。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: const SizedBox.shrink(),
    );
  }
}
