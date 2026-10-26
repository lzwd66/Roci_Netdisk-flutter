import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:net_disk/app.dart';
import 'package:net_disk/pages/file_list_page.dart';

void main() {
  testWidgets('应用启动后加载并显示根目录模拟数据', (WidgetTester tester) async {
    // 调大测试视口：ListView.builder 只构建可见条目，
    // 默认 800x600 视口装不下 9 个条目，末尾条目不会存在。
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NetDiskApp());
    await tester.pumpAndSettle();

    expect(find.text('docs'), findsOneWidget);
    expect(find.text('example.txt'), findsOneWidget);
    expect(find.text('测试文件.txt'), findsOneWidget);
  });

  testWidgets('空目录显示空状态提示', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FileListPage(path: 'empty_demo')),
    );
    await tester.pumpAndSettle();

    expect(find.text('空目录'), findsOneWidget);
  });

  testWidgets('点击目录进入子目录并加载其内容', (WidgetTester tester) async {
    await tester.pumpWidget(const NetDiskApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('docs'));
    await tester.pumpAndSettle();

    expect(find.text('guide.txt'), findsOneWidget);
    expect(find.text('docs'), findsOneWidget); // AppBar 标题
  });

  testWidgets('加载失败显示错误信息与重试按钮', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: FileListPage(path: 'error_demo')),
    );
    await tester.pumpAndSettle();

    expect(find.text('无法连接服务器（模拟错误）'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });

  testWidgets('底部导航可在主页、文件、我的之间切换', (WidgetTester tester) async {
    await tester.pumpWidget(const NetDiskApp());
    await tester.pumpAndSettle();

    // 默认停在“文件”页，保持原来的启动行为。
    expect(find.text('docs'), findsOneWidget);

    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    expect(find.text('我的（待完善）'), findsOneWidget);

    await tester.tap(find.text('主页'));
    await tester.pumpAndSettle();
    expect(find.text('主页（待完善）'), findsOneWidget);

    await tester.tap(find.text('文件'));
    await tester.pumpAndSettle();
    expect(find.text('docs'), findsOneWidget);
  });
}
