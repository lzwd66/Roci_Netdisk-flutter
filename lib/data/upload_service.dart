import 'dart:io';

import 'package:dio/dio.dart';

import 'package:net_disk/data/api_client.dart';

/// 上传失败时抛出，message 可直接展示给用户。
class UploadException implements Exception {
  const UploadException(this.message);

  final String message;

  @override
  String toString() => message;
}

typedef UploadProgressCallback = void Function(int sent, int total);

/// 单文件上传：调用 `POST /api/upload`，字段为 path + file。
class UploadService {
  final ApiClient _apiClient = ApiClient();

  Future<String> upload({
    required String localPath,
    required String fileName,
    required String targetPath,
    UploadProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final file = File(localPath);
      if (!await file.exists()) {
        throw const UploadException('本地文件不存在，请重新选择');
      }

      final multipartFile = await MultipartFile.fromFile(
        localPath,
        filename: fileName,
      );

      final Map<String, dynamic> fields = {
        if (targetPath.isNotEmpty) 'path': targetPath,
        'file': multipartFile,
      };

      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/api/upload',
        data: FormData.fromMap(fields),
        cancelToken: cancelToken,
        onSendProgress: onProgress,
        options: Options(
          sendTimeout: const Duration(minutes: 5),
        ),
      );

      final savedName = response.data?['savedName'];
      if (savedName is! String || savedName.isEmpty) {
        throw const UploadException('服务器没有返回保存文件名');
      }
      return savedName;
    } on UploadException {
      rethrow;
    } on DioException catch (e) {
      throw UploadException(_messageFor(e));
    } on FileSystemException {
      throw const UploadException('读取本地文件失败');
    }
  }

  String _messageFor(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final error = data['error'];
      if (error is Map) {
        final message = error['message'];
        if (message is String && message.isNotEmpty) {
          return message;
        }
        final code = error['code'];
        if (code == 'INVALID_PATH') {
          return '目标目录不存在或不是目录';
        }
        if (code == 'NO_FILE') {
          return '没有选择文件';
        }
        if (code == 'EMPTY_FILENAME') {
          return '文件名为空或含非法字符';
        }
      }
    }

    switch (e.response?.statusCode) {
      case 400:
        return '上传请求不合法';
      case 500:
        return '服务器保存文件失败';
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return '上传超时，请重试';
      case DioExceptionType.connectionError:
        return '无法连接服务器，请检查网络';
      case DioExceptionType.cancel:
        return '上传已取消';
      default:
        return '上传失败，请重试';
    }
  }
}
