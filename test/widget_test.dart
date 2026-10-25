import 'package:flutter_test/flutter_test.dart';

import 'package:net_disk/app.dart';

void main() {
  testWidgets('应用启动后显示文件列表占位页', (WidgetTester tester) async {
    await tester.pumpWidget(const NetDiskApp());

    expect(find.text('文件列表将在这里显示'), findsOneWidget);
  });
}
