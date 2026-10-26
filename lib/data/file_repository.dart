import 'package:net_disk/models/file.dart';

/// 数据访问失败时抛出，message 为可直接展示给用户的描述。
class FileRepositoryException implements Exception {
  const FileRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 目录数据的访问入口（当前为【模拟数据实现】）。
///
/// 数据取自 docs/api-v2.md 第 7 节的联调测试集，并模拟 500ms 网络延迟。
/// 其中 error_demo 目录用于演示请求失败场景，并非真实数据。
/// Commit 5 将把内部实现替换为真实的 /api/list 请求，页面代码无需改动。
class FileRepository {
  static final DateTime _mockTime = DateTime(2026, 10, 22, 8, 49, 57);

  final Map<String, List<File>> _mockFs = {
    '': [
      File(name: 'docs', isDirectory: true, modifiedAt: _mockTime),
      File(
          name: 'empty.txt', isDirectory: false, size: 0, modifiedAt: _mockTime),
      File(name: 'empty_demo', isDirectory: true, modifiedAt: _mockTime),
      File(name: 'error_demo', isDirectory: true, modifiedAt: _mockTime),
      File(
          name: 'example.txt',
          isDirectory: false,
          size: 198,
          modifiedAt: _mockTime),
      File(
          name: 'hello.txt',
          isDirectory: false,
          size: 176,
          modifiedAt: _mockTime),
      File(
          name: 'with space.txt',
          isDirectory: false,
          size: 81,
          modifiedAt: _mockTime),
      File(
          name: '欢迎.txt', isDirectory: false, size: 77, modifiedAt: _mockTime),
      File(
          name: '测试文件.txt',
          isDirectory: false,
          size: 197,
          modifiedAt: _mockTime),
    ],
    'docs': [
      File(name: 'nested', isDirectory: true, modifiedAt: _mockTime),
      File(
          name: 'guide.txt',
          isDirectory: false,
          size: 195,
          modifiedAt: _mockTime),
    ],
    // 演示用空目录，非真实数据。
    'empty_demo': [],

    // deep.txt 大小为示例值。
    'docs/nested': [
      File(
          name: 'deep.txt',
          isDirectory: false,
          size: 12,
          modifiedAt: _mockTime),
    ],
    // error_demo 故意不在表中：请求它时在下方直接抛出模拟异常。
  };

  Future<List<File>> listDirectory(String path) async {
    // 模拟网络延迟，让页面的加载状态可以被观察到。
    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (path == 'error_demo') {
      throw const FileRepositoryException('无法连接服务器（模拟错误）');
    }

    final items = _mockFs[path];
    if (items == null) {
      throw const FileRepositoryException('路径不存在或访问被拒绝');
    }
    return items;
  }
}
