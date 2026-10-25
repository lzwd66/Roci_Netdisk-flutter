import 'package:flutter/material.dart';

/// 文件列表页（应用主页面）。
/// 当前为占位骨架，后续 Commit 将在此实现目录列表与加载/空/错误状态。
class FileListPage extends StatelessWidget {
  const FileListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NetDisk'),
      ),
      body: const Center(
        child: Text('文件列表将在这里显示'),
      ),
    );
  }
}
