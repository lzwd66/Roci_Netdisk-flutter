import 'package:flutter/material.dart';

import 'package:net_disk/pages/settings_page.dart';

/// 我的：空顶栏 + 右上角设置入口；正文暂保持占位。
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const SettingsPage(),
                ),
              );
            },
            icon: const Icon(Icons.settings),
            tooltip: '设置',
          ),
        ],
      ),
      body: const Center(child: Text('我的（待完善）')),
    );
  }
}
