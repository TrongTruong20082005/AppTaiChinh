import 'package:flutter_test/flutter_test.dart';

import 'package:doan_ltdd/main.dart';

void main() {
  testWidgets('Nhóm 11 app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const Nhom11App());
    expect(find.text('Nhóm 11'), findsWidgets);
  });
}
