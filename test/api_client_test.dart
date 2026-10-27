import 'package:flutter_test/flutter_test.dart';
import 'package:net_disk/data/api_client.dart';

void main() {
  test('ApiClient 使用固定服务器地址和超时配置', () {
    final client = ApiClient();

    expect(client.dio.options.baseUrl, 'http://172.23.229.126:5000');
    expect(client.dio.options.connectTimeout, const Duration(seconds: 10));
    expect(client.dio.options.receiveTimeout, const Duration(seconds: 30));
    expect(client.dio.options.sendTimeout, const Duration(seconds: 30));
  });
}
