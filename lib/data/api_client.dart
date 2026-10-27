import 'package:dio/dio.dart';

/// 集中维护固定服务器地址和 Dio 配置，后续 Repository、下载、上传都从这里拿客户端。
/// 固定服务器地址：同一局域网内的后端。
/// 如果部署地址变化，只需要改这一处。
/// tju 插网线提供固定 ipv4
const String serverBaseUrl = 'http://172.23.229.126:5000';

/// HTTP 客户端：统一维护 baseUrl 和超时。
/// 后续的目录、下载、上传都通过这个客户端发请求。
class ApiClient {
  ApiClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: serverBaseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 30),
          ),
        );

  final Dio dio;
}
