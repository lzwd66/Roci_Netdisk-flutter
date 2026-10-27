import 'package:dio/dio.dart';

import 'package:net_disk/data/api_client.dart';
import 'package:net_disk/models/file.dart';

/// 数据访问失败时抛出，message 为可直接展示给用户的描述。
class FileRepositoryException implements Exception {
  const FileRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 目录数据的访问入口：调用服务端 `GET /api/list`。
class FileRepository {
  final ApiClient _apiClient = ApiClient();

  Future<List<File>> listDirectory(String path) async {
    try {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/api/list',
        queryParameters: path.isEmpty ? null : {'path': path},
      );

      final items = response.data?['items'];
      if (items is! List) {
        throw const FileRepositoryException('老大老大，你传来的数据我不认得呜');
      }

      return items
          .map((item) => File.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } on FileRepositoryException {
      rethrow;
    } on DioException catch (e) {
      throw FileRepositoryException(_messageFor(e));
    } on FormatException {
      throw const FileRepositoryException('老大老大，你传来的数据我不认得呜');
    } on TypeError {
      throw const FileRepositoryException('老大老大，你传来的数据我不认得呜');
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
      }
    }

    switch (e.response?.statusCode) {
      case 400:
        return '老大，路径不合法呜';
      case 403:
        return '老大不让我偷看这个...';
      case 404:
        return '我不怕！根本没有这样的文件！';
      case 500:
        return '老大，老大好像坏了，坏了';
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return '老.....大，你.....';
      case DioExceptionType.connectionError:
        return '我在赛博世界里迷路了，呜呜';
      default:
        return '加载失败，请重试';
    }
  }
}
