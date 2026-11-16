import 'package:flutter/material.dart';

import 'package:net_disk/data/upload_manager.dart';
import 'package:net_disk/pages/transfer_page.dart';

/// 主页：后续可以放常用入口；目前提供上传/下载任务页入口，
/// 以及临时的上传缓存清理按钮（后续设置页完善后并入）。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('主页')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.swap_vert),
              title: const Text('File ⇄ Transfer'),
              subtitle: const Text('查看上传/下载任务'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const TransferPage(),
                  ),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cleaning_services),
              title: const Text('清理上传缓存'),
              subtitle: const Text('释放上传时留在本地的临时文件'),
              onTap: () async {
                final cleared = await UploadManager.instance.clearUploadCache();
                if (!context.mounted) {
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      cleared ? '已清理上传缓存' : '有上传任务正在进行，请结束后再清理',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
