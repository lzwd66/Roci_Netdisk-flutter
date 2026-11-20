import 'package:net_disk/data/api_client.dart';

/// 根据上传请求返回的 savedName 合成文件下载直链
String buildDownloadUrl(String serverPath) {
  final encodedPath =
      serverPath.split('/').map(Uri.encodeComponent).join('/');
  return '$serverBaseUrl/download/$encodedPath';
}
