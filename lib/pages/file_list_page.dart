import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:net_disk/data/download_manager.dart';
import 'package:net_disk/data/file_list_refresh.dart';
import 'package:net_disk/data/file_repository.dart';
import 'package:net_disk/data/upload_manager.dart';
import 'package:net_disk/models/file.dart';
import 'package:net_disk/models/transfer_task.dart';
import 'package:net_disk/theme/app_styles.dart';
import 'package:net_disk/utils/filename.dart';

/// 文件列表页：展示一个服务端目录的内容。
/// [path] 为要显示的目录（空字符串 = 根目录）；
/// 进入子目录时通过 Navigator 压入新的 FileListPage，返回键自动回到上级。
class FileListPage extends StatefulWidget {
  // 构造函数，传入当前目录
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
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    FileListRefresh.instance.addListener(_onFileListChanged);
    _load();
  }

  @override
  void dispose() {
    FileListRefresh.instance.removeListener(_onFileListChanged);
    super.dispose();
  }

  void _onFileListChanged() {
    if (!mounted) {
      return;
    }
    _load();
  }

  Future<void> _load() async {
    final generation = ++_loadGeneration;

    // 有旧列表时刷新不切回 loading，失败也保留旧列表；
    // 从未成功加载过时才进入 loading/error 页面。
    final hasLoaded = _status == _LoadStatus.loaded;
    // 偷懒，直接不 setState
    if (!hasLoaded) {
      setState(() {
        _status = _LoadStatus.loading;
      });
    }

    try {
      final items = await _repository.listDirectory(widget.path);
      if (!mounted || generation != _loadGeneration) {
        return;
      }
      setState(() {
        _items = items;
        _status = _LoadStatus.loaded;
      });
      if (hasLoaded) {
        _showRefreshResult(success: true);
      }
    } on FileRepositoryException catch (e) {
      if (generation != _loadGeneration) {
        return;
      }
      if (hasLoaded) {
        _showRefreshResult(success: false);
      } else {
        _toError(e.message);
      }
    } catch (_) {
      if (generation != _loadGeneration) {
        return;
      }
      if (hasLoaded) {
        _showRefreshResult(success: false);
      } else {
        // 非预期异常不展示内部细节，只提示重试。
        _toError('加载失败，请重试');
      }
    }
  }

  /// 只在当前可见的文件页显示刷新结果，避免多个挂载页重复弹底栏提示。
  void _showRefreshResult({required bool success}) {
    if (!mounted) {
      return;
    }
    final parentRoute = ModalRoute.of(Navigator.of(context).context);
    if (ModalRoute.of(context)?.isCurrent != true ||
        parentRoute?.isCurrent == false ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? '刷新成功' : '刷新失败'),
        duration: const Duration(seconds: 2),
      ),
    );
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

  // 在文件目录点击，看看是不是目录，是就进去，不是就下载。！
  void _onItemTapped(File item) {
    if (item.isDirectory) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => FileListPage(path: _pathFor(item)),
        ),
      );
    } else {
      _download(item);
    }
  }

  String _pathFor(File item) {
    return widget.path.isEmpty ? item.name : '${widget.path}/${item.name}';
  }

  Future<void> _download(File item) async {
    final size = _formatSize(item.size);
    final content = size.isEmpty
        ? '你要吃“${item.name}”吗？'
        : '你要吃“${item.name}”吗？\n大小：$size';

    final confirmed = await _confirmDownload(
      title: '下载文件',
      content: content,
    );
    if (!mounted) {
      return;
    }
    if (!confirmed) {
      return;
    }

    _enqueueDownload(item, isFolder: false);
  }

  /// 文件夹点击仍然进入目录；只有长按才进入这里，生成打包下载任务。
  Future<void> _downloadFolder(File item) async {
    final confirmed = await _confirmDownload(
      title: '下载文件夹.zip',
      content: '你要吃“${item.name}”.zip 吗？\n'
          '服务端同步打包，文件夹较大时需要等待。',
    );
    if (!mounted) {
      return;
    }
    if (!confirmed) {
      return;
    }

    _enqueueDownload(item, isFolder: true);
  }

  Future<bool> _confirmDownload({
    required String title,
    required String content,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('下载'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _enqueueDownload(File item, {required bool isFolder}) async {
    final fileName = isFolder ? _zipFileName(item.name) : item.name;
    final started = await DownloadManager.instance.start(
      remotePath: _pathFor(item),
      fileName: fileName,
      isFolder: isFolder,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          started
              ? (isFolder
                  ? '已加入打包下载列表，可在传输页查看进度'
                  : '已加入下载列表，可在传输页查看进度')
              : (isFolder ? '这个文件夹正在打包下载' : '这个文件正在下载中'),
        ),
      ),
    );
  }

  String _zipFileName(String folderName) {
    return folderName.toLowerCase().endsWith('.zip')
        ? folderName
        : '$folderName.zip';
  }

  Future<void> _pickAndUpload() async {
    try {
      final picked = await FilePicker.pickFile();
      if (!mounted) {
        return;
      }
      if (picked == null) {
        return;
      }

      final localPath = picked.path;
      if (localPath == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('无法读取文件路径，请重新选择')),
        );
        return;
      }

      await UploadManager.instance.start(
        localPath: localPath,
        fileName: picked.name,
        targetPath: widget.path,
        onFinished: (task) {
          if (!mounted) {
            return;
          }
          if (task.status == TransferStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('上传成功：${task.serverPath ?? task.fileName}'),
              ),
            );
          } else if (task.status == TransferStatus.failed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('上传失败：${task.error ?? '请重试'}')),
            );
          }
        },
      );

      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已加入上传列表，可在传输页查看进度')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('选择文件失败，请重试')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.path.isEmpty ? '/' : widget.path),
        actions: [
          IconButton(
            onPressed: _pickAndUpload,
            icon: const Icon(Icons.upload_file),
            tooltip: '上传文件',
          ),
        ],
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
              return ListTile(
                dense: true, // 压缩高度，好看一点
                visualDensity: VisualDensity.compact, // 接着压缩高度
                // 短文件名保持 36；长文件名让 ListTile 自动换行并撑高。
                minTileHeight: 36,
                minVerticalPadding: 0,
                subtitleTextStyle: AppStyles.listSubtitle(context),
                leading: SvgPicture.asset(
                  item.isDirectory
                      ? 'assets/file_icons/folder.svg'
                      : Filename.icon(item.name),
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                ),
                title: Text(item.name),
                subtitle: _subtitleFor(item),
                onTap: () => _onItemTapped(item),
                onLongPress: item.isDirectory
                    ? () => _downloadFolder(item)
                    : null,
              );
            },
          ),
        );
    }
  }

  Widget _subtitleFor(File item) {
    final size = item.isDirectory ? '' : _formatSize(item.size);
    final date = _formatDate(item.modifiedAt);

    return Row(
      children: [
        SizedBox(
          width: 16,
        ),
        SizedBox(
          width: 72,
          child: Text(
            size,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: Text(
            date,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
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
