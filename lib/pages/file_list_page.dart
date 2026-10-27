import 'package:flutter/material.dart';
import 'package:net_disk/data/file_repository.dart';
import 'package:net_disk/models/file.dart';
import 'package:net_disk/utils/filename.dart';

/// 文件列表页：展示一个服务端目录的内容。
/// [path] 为要显示的目录（空字符串 = 根目录）；
/// 进入子目录时通过 Navigator 压入新的 FileListPage，返回键自动回到上级。
class FileListPage extends StatefulWidget {
  const FileListPage({super.key, this.path = ''});

  final String path;

  @override
  State<FileListPage> createState() => _FileListPageState();
}

/// 页面当前的加载状态。
enum _LoadStatus { loading, loaded, error }

class _FileListPageState extends State<FileListPage> {
  final FileRepository _repository = FileRepository();

  _LoadStatus _status = _LoadStatus.loading;
  List<File> _items = const [];
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _status = _LoadStatus.loading;
    });
    try {
      final items = await _repository.listDirectory(widget.path);
      // to prevent setState() deloaded items
      if (!mounted) {
        return;
      }
      setState(() {
        _items = items;
        _status = _LoadStatus.loaded;
      });
    } on FileRepositoryException catch (e) {
      _toError(e.message);
    } catch (_) {
      // 非预期异常不展示内部细节，只提示重试。
      _toError('加载失败，请重试');
    }
  }

  void _toError(String message) {
    if (!mounted) {
      return;
    }
    setState(() {
      _errorMessage = message;
      _status = _LoadStatus.error;
    });
  }

  void _onItemTapped(File item) {
    if (item.isDirectory) {
      final childPath =
          widget.path.isEmpty ? item.name : '${widget.path}/${item.name}';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => FileListPage(path: childPath),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('下载功能将在后续版本提供')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.path.isEmpty ? '/' : widget.path),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    switch (_status) {
      /// page 1: Loading
      case _LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());

      /// page 2: loaded error
      case _LoadStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMessage),
              const SizedBox(height: 14),
              ElevatedButton(onPressed: _load, child: const Text('重试')),
            ],
          ),
        );

      /// page 3: 200
      case _LoadStatus.loaded:
        if (_items.isEmpty) {
          return const Center(child: Text('空目录'));
        }
        return RefreshIndicator(
          onRefresh: _load,
          child: ListView.builder(
            // 条目很少时也允许下拉刷新。
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return SizedBox(
                height: 36,
                child: ListTile(
                  dense: true, // 压缩高度，好看一点
                  visualDensity: VisualDensity.compact, // 接着压缩高度
                  leading: Image.asset(
                    item.isDirectory
                        ? 'assets/file_icons/folder.png'
                        : Filename.icon(item.name),
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                  ),
                  title: Text(item.name),
                  subtitle: Text(_subtitleFor(item)),
                  onTap: () => _onItemTapped(item),
                ),
              );
            },
          ),
        );
    }
  }

  String _subtitleFor(File item) {
    final parts = <String>[
      if (!item.isDirectory) _formatSize(item.size),
      _formatDate(item.modifiedAt),
    ].where((part) => part.isNotEmpty).toList();
    return parts.join(' · ');
  }

  static String _formatSize(int? bytes) {
    if (bytes == null) {
      return '';
    }
    const units = ['B', 'KB', 'MB', 'GB'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit += 1;
    }
    final number =
        unit == 0 ? value.toInt().toString() : value.toStringAsFixed(1);
    return '$number ${units[unit]}';
  }

  static String _formatDate(DateTime? time) {
    if (time == null) {
      return '';
    }
    final local = time.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}
