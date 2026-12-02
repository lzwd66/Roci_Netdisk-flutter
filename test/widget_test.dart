import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:net_disk/pages/file_list_page.dart';
import 'package:net_disk/pages/home_page.dart';
import 'package:net_disk/pages/main_shell.dart';
import 'package:net_disk/pages/profile_page.dart';
import 'package:net_disk/pages/transfer_page.dart';

void main() {
  testWidgets('主页显示任务页入口', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    expect(find.byIcon(Icons.swap_vert), findsOneWidget);
  });

  testWidgets('我的页面设置入口打开空设置页', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));

    expect(find.text('我的（待完善）'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    expect(find.text('设置'), findsOneWidget);
  });

  testWidgets('上传下载页可在下载/上传两个 tab 间切换', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: TransferPage()));
    await tester.pumpAndSettle();

    expect(find.text('暂无下载任务'), findsOneWidget);

    await tester.tap(find.text('上传'));
    await tester.pumpAndSettle();
    expect(find.text('暂无上传任务'), findsOneWidget);

    await tester.tap(find.text('下载'));
    await tester.pumpAndSettle();
    expect(find.text('暂无下载任务'), findsOneWidget);
  });

  testWidgets('子目录保留底栏，切换标签后能逐级返回', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    await tester.pumpAndSettle();

    Future<void> pushDirectory(String path) async {
      final page = tester.element(find.byType(FileListPage));
      Navigator.of(page).push(
        MaterialPageRoute<void>(builder: (_) => FileListPage(path: path)),
      );
      await tester.pumpAndSettle();
    }

    await pushDirectory('docs');
    await pushDirectory('docs/notes');
    expect(find.text('docs/notes'), findsOneWidget);
    expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('设置'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('我的（待完善）'), findsOneWidget);

    await tester.tap(find.text('Files'));
    await tester.pumpAndSettle();
    expect(find.text('docs/notes'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('docs'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('/'), findsOneWidget);
    expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
  });
}
