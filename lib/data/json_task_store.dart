import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:net_disk/models/transfer_task.dart';

/// 下载/上传共用的 JSON 任务存储。
/// 文件按 createdAt 升序保存；单条坏数据跳过；写入串行化。
class JsonTaskStore<T extends TransferTask> {
  JsonTaskStore({required this.fileName, required this.fromJson});

  final String fileName;
  final T Function(Map<String, dynamic> json) fromJson;

  Future<void> _writeQueue = Future<void>.value();

  Future<List<T>> load() async {
    try {
      final file = await _file();
      if (!await file.exists()) {
        return <T>[];
      }

      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) {
        return <T>[];
      }

      final loaded = <T>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        try {
          loaded.add(fromJson(item));
        } catch (_) {
          // 单条坏数据跳过，不让整个历史记录失效。
        }
      }

      loaded.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return loaded;
    } catch (_) {
      // 文件不存在或损坏时从空列表开始。
      return <T>[];
    }
  }

  Future<void> save(List<T> tasks) {
    final sorted = [...tasks]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final payload = sorted.map((task) => task.toJson()).toList();

    _writeQueue = _writeQueue.then((_) async {
      try {
        final file = await _file();
        await file.writeAsString(jsonEncode(payload), flush: true);
      } catch (_) {
        // 缓存写失败不阻塞传输。
      }
    });
    return _writeQueue;
  }

  Future<File> _file() async {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    return File(p.join(dir.path, fileName));
  }
}
