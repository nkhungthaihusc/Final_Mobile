// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:final_mobile/main.dart';
import 'package:final_mobile/features/gio_hang/gio_hang.dart';

void main() {
  testWidgets('App renders the cart page', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(GioHangPage), findsOneWidget);
    expect(find.text('Thanh toán'), findsOneWidget);
  });
}
