import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:net_disk/data/api_client.dart';

/// 下载失败时抛出，message 可直接展示给用户。
class DownloadException implements Exception {
  const DownloadException(this.message);

  final String message;

  @override
  String toString() => message;
}

typedef DownloadProgressCallback = void Function(int received, int total);

/// 单文件 / 文件夹打包下载：保存到应用专属 Download 目录。
class DownloadService {
  final ApiClient _apiClient = ApiClient();

  /// [isFolder] 为 true 时调用 `/download_folder/<path>`，下载 zip。
  Future<String> download({
    required String remotePath,
    required String fileName,
    bool isFolder = false,
    DownloadProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final downloadDir = await _downloadDirectory();
      await downloadDir.create(recursive: true);

      final baseName = p.basename(fileName);
      final safeName = baseName.isEmpty ? 'download' : baseName;
      final savePath = p.join(downloadDir.path, safeName);

      final encodedPath =
          remotePath.split('/').map(Uri.encodeComponent).join('/');
      final endpoint = isFolder
          ? '/download_folder/$encodedPath'
          : '/download/$encodedPath';

      await _apiClient.dio.download(
        endpoint,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: onProgress,
        // 文件夹在服务端同步打包，响应前可能等待较久。
        options: isFolder
            ? Options(receiveTimeout: const Duration(minutes: 5))
            : null,
      );

      return savePath;
    } on DioException catch (e) {
      throw DownloadException(_messageFor(e));
    } on FileSystemException {
      throw const DownloadException('保存文件失败，请检查存储空间');
    }
  }

  /// Android 上是应用专属外部存储的 Download 目录
  /// （Android/data/<包名>/files/Download）。
  /// 写入系统公共 Download 需要 MediaStore/SAF，后续单独处理。
  Future<Directory> _downloadDirectory() async {
    try {
      final dir = await getDownloadsDirectory();
      if (dir != null) {
        return dir;
      }
    } on UnsupportedError {
      // 某些平台没有 Download 概念，回退到应用文档目录。
    }

    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'Download'));
  }

  String _messageFor(DioException e) {
    switch (e.response?.statusCode) {
      case 400:
        return '文件路径不合法';
      case 403:
        return '没有权限下载这个文件';
      case 404:
        return '文件不存在或已被删除';
      case 500:
        return '服务器下载失败';
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return '下载超时，请重试';
      case DioExceptionType.connectionError:
        return '无法连接服务器，请检查网络';
      case DioExceptionType.cancel:
        return '下载已取消';
      default:
        return '下载失败，请重试';
    }
  }
}
