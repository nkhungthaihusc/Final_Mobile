import 'package:final_mobile/features/gio_hang/gio_hang.dart';
import 'package:final_mobile/features/history/HistoryPage.dart';
import 'package:final_mobile/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets('Hiển thị 4 tab: Trang chủ, Giỏ hàng, Lịch sử và Tài khoản',
      (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(const BookStoreApp());

    // Trang chủ
    expect(find.text('Xin chào,'), findsOneWidget);
    expect(find.text('Minh Anh'), findsOneWidget);
    expect(find.text('#GS-89641'), findsOneWidget);
    expect(find.text('Danh mục'), findsOneWidget);
    expect(find.text('Sách nổi bật'), findsOneWidget);

    // Giỏ hàng
    await tester.tap(find.text('Giỏ hàng'));
    await tester.pumpAndSettle();
    expect(find.byType(GioHangPage), findsOneWidget);
    expect(find.text('Thanh toán'), findsOneWidget);

    // Lịch sử
    await tester.tap(find.text('Lịch sử'));
    await tester.pumpAndSettle();
    expect(find.byType(LichSuMuaHangPage), findsOneWidget);

    // Tài khoản
    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();

    expect(find.text('Nguyễn Minh Anh'), findsOneWidget);
    expect(find.text('Mã KH: KH001'), findsOneWidget);
    expect(find.text('Thông tin khách hàng'), findsOneWidget);
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsOneWidget);

    // Cuộn tới công tắc Thông báo rồi bật/tắt
    final switchFinder = find.byType(Switch);
    await tester.ensureVisible(switchFinder);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(switchFinder).value, isTrue);
    await tester.tap(switchFinder);
    await tester.pump();
    expect(tester.widget<Switch>(switchFinder).value, isFalse);
  });

  testWidgets('Tìm kiếm và lọc danh mục trên Trang chủ', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(const BookStoreApp());

    await tester.enterText(find.byType(TextField), 'Nhà giả kim');
    await tester.pump();

    expect(find.text('Nhà giả kim'), findsAtLeastNWidgets(1));
    expect(find.text('Mắt biếc'), findsNothing);

    await tester.tap(find.byTooltip('Xóa tìm kiếm'));
    await tester.pump();

    await tester.tap(find.text('Thiếu nhi'));
    await tester.pump();

    expect(find.text('Dế Mèn phiêu lưu ký'), findsAtLeastNWidgets(1));
    expect(find.text('Nhà giả kim'), findsNothing);
  });
}
