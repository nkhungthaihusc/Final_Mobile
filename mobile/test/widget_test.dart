import 'package:final_mobile/core/models/book_model.dart';
import 'package:final_mobile/features/gio_hang/gio_hang.dart';
import 'package:final_mobile/features/history/history_page.dart';
import 'package:final_mobile/features/home_page/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:final_mobile/main.dart';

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

    // Trang chủ (chưa có dữ liệu API)
    expect(find.text('Xin chào,'), findsOneWidget);
    expect(find.text('Khách'), findsOneWidget);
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
    expect(find.text('Không tìm thấy đơn hàng nào'), findsOneWidget);

    // Tài khoản
    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa đăng nhập'), findsOneWidget);
    expect(find.text('Thông tin khách hàng'), findsOneWidget);
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsOneWidget);

    // Bật/tắt công tắc Thông báo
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
    await tester.pumpWidget(
      const MaterialApp(
        home: HomePage(
          categories: [
            BookCategory(
              id: 'van-hoc',
              label: 'Văn học',
              icon: Icons.menu_book_rounded,
              iconColor: Colors.blue,
              bgColor: Colors.lightBlueAccent,
            ),
            BookCategory(
              id: 'thieu-nhi',
              label: 'Thiếu nhi',
              icon: Icons.rocket_launch_rounded,
              iconColor: Colors.orange,
              bgColor: Colors.orangeAccent,
            ),
          ],
          books: [
            BookModel(
              id: 'b1',
              title: 'Sách A',
              author: 'Tác giả A',
              price: 100000,
              categoryId: 'van-hoc',
            ),
            BookModel(
              id: 'b2',
              title: 'Sách B',
              author: 'Tác giả B',
              price: 80000,
              categoryId: 'thieu-nhi',
            ),
          ],
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Sách A');
    await tester.pump();
    expect(find.text('Sách A'), findsAtLeastNWidgets(1));
    expect(find.text('Sách B'), findsNothing);

    await tester.tap(find.byTooltip('Xóa tìm kiếm'));
    await tester.pump();

    await tester.tap(find.text('Thiếu nhi'));
    await tester.pump();
    expect(find.text('Sách B'), findsAtLeastNWidgets(1));
    expect(find.text('Sách A'), findsNothing);
  });
}
