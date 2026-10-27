import 'package:flutter/material.dart';

import 'package:net_disk/pages/transfer_page.dart';

/// 主页：后续可以放常用入口；目前只提供上传/下载任务页的入口。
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
        ],
      ),
    );
  }
}
