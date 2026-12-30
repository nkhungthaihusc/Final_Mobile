import 'package:final_mobile/core/config/app_config.dart';
import 'package:final_mobile/core/models/book_model.dart';
import 'package:final_mobile/core/models/don_hang.dart';
import 'package:final_mobile/core/models/order_model.dart';
import 'package:final_mobile/core/models/sp_giohang.dart';
import 'package:final_mobile/core/models/user_model.dart';
import 'package:final_mobile/core/widgets/app_toast.dart';
import 'package:final_mobile/features/gio_hang/gio_hang.dart';
import 'package:final_mobile/features/history/history_page.dart';
import 'package:final_mobile/features/home_page/book_detail_page.dart';
import 'package:final_mobile/features/home_page/home_page.dart';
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
  test('Parse JSON models từ API backend', () {
    final user = KhachHang.fromJson({
      'makh': 7,
      'hoten': 'Nguyễn Văn A',
      'diachi': 'Huế',
      'sodt': '0912345678',
      'email': 'a@example.com',
      'tendn': 'usera',
    });
    expect(user.makh, 7);
    expect(user.tendn, 'usera');

    final category = BookCategory.fromJson({
      'maLoai': 'van-hoc',
      'tenLoai': 'Văn học',
    });
    expect(category.id, 'van-hoc');
    expect(category.label, 'Văn học');

    final book = BookModel.fromJson({
      'maSach': 'S01',
      'tenSach': 'Mắt biếc',
      'tacGia': 'Nguyễn Nhật Ánh',
      'gia': 110000,
      'maLoai': 'van-hoc',
      'soLuong': 15,
      'soTap': '1',
      'anh': 'image_sach/b1.jpg',
      'ngayNhap': '2026-01-10T00:00:00',
    });
    expect(book.coverUrl, 'assets/image_sach/b1.jpg');
    expect(book.stock, 15);
    expect(book.volume, '1');
    expect(book.createdAt, DateTime(2026, 1, 10));
    expect(book.formattedPrice, '110.000 đ');

    final cartItem = SpGioHang.fromJson({
      'machitiethd': 12,
      'masach': 'S01',
      'tensach': 'Mắt biếc',
      'tacgia': 'Nguyễn Nhật Ánh',
      'gia': 110000,
      'hinhanh': 'https://example.com/a.jpg',
      'soluong': 2,
    });
    expect(cartItem.hinhanh, 'https://example.com/a.jpg');
    expect(cartItem.thanhtien, 220000);

    final historyItem = DonHang.fromJson({
      'maHoaDon': 5,
      'tenSach': 'Mắt biếc',
      'soLuongMua': 2,
      'gia': 220000,
      'daMua': true,
      'anh': 'images/matbiec.jpg',
    });
    expect(historyItem.maDon, 'HD5');
    expect(historyItem.daThanhToan, isTrue);
    expect(historyItem.anhUrl, '${AppConfig.baseUrl}/images/matbiec.jpg');

    final summary = OrderSummaryModel.fromJson({
      'maHoaDon': 5,
      'itemCount': 2,
      'totalPrice': 220000,
      'daMua': false,
    });
    expect(summary.orderCode, 'HD5');
    expect(summary.status, OrderPaymentStatus.pending);
    expect(summary.progressStep, 0);

    expect(AppConfig.resolveImageUrl('  /a.png '), '${AppConfig.baseUrl}/a.png');
    expect(AppConfig.resolveImageUrl(''), '');
  });

  testWidgets('Hiển thị 4 tab: Trang chủ, Giỏ hàng, Lịch sử và Tài khoản',
      (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(const BookStoreApp());

    // Trang chủ
    expect(find.text('Xin chào,'), findsOneWidget);
    expect(find.text('Khách'), findsOneWidget);
    expect(find.text('Danh mục'), findsOneWidget);
    expect(find.text('Sách nổi bật'), findsOneWidget);

    // Giỏ hàng (chưa đăng nhập)
    await tester.tap(find.text('Giỏ hàng'));
    await tester.pumpAndSettle();
    expect(find.byType(GioHangPage), findsOneWidget);
    expect(find.text('Vui lòng đăng nhập để xem giỏ hàng'), findsOneWidget);

    // Lịch sử (chưa đăng nhập)
    await tester.tap(find.text('Lịch sử'));
    await tester.pumpAndSettle();
    expect(find.byType(LichSuMuaHangPage), findsOneWidget);
    expect(
      find.text('Vui lòng đăng nhập để xem lịch sử mua hàng'),
      findsOneWidget,
    );

    // Tài khoản (chưa đăng nhập: ẩn thông tin khách hàng --, hiện nút đăng nhập)
    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn chưa đăng nhập'), findsOneWidget);
    expect(find.text('Tạo tài khoản mới'), findsOneWidget);
    expect(find.text('Thông tin khách hàng'), findsNothing);
    expect(find.text('Mã KH: --'), findsNothing);
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsWidgets);

    // Bật/tắt công tắc Thông báo
    final switchFinder = find.byType(Switch);
    await tester.ensureVisible(switchFinder);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(switchFinder).value, isTrue);
    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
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

  testWidgets('Chi tiết sách hiển thị thông tin và gửi đúng số lượng khi thêm',
      (tester) async {
    _usePhoneViewport(tester);
    int? capturedQty;
    await tester.pumpWidget(
      MaterialApp(
        home: BookDetailPage(
          book: const BookModel(
            id: 'b1',
            title: 'Lập trình Dart',
            author: 'Tác giả X',
            price: 120000,
            categoryId: 'Tin',
            stock: 5,
            volume: '2',
          ),
          categoryLabel: 'Tin học',
          onAddToCart: (_, qty) async {
            capturedQty = qty;
            return true;
          },
        ),
      ),
    );

    expect(find.text('Lập trình Dart'), findsAtLeastNWidgets(1));
    expect(find.text('Còn 5 cuốn'), findsOneWidget);
    expect(find.text('Tin học'), findsAtLeastNWidgets(1));

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();
    await tester.tap(find.text('Thêm vào giỏ'));
    await tester.pump();
    expect(capturedQty, 2);
  });

  testWidgets('AppToast hiển thị từ trên xuống và tự ẩn', (tester) async {
    _usePhoneViewport(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () =>
                  AppToast.success(context, 'Đăng nhập thành công'),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập thành công'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập thành công'), findsNothing);
  });

  testWidgets('Lịch sử gom theo mã hóa đơn mới nhất lên đầu và mở chi tiết',
      (tester) async {
    _usePhoneViewport(tester);
    final orders = [
      DonHang(
        maHoaDon: 1,
        maDon: 'HD1',
        tenSach: 'Sách cũ',
        soLuong: 1,
        gia: 50000,
        daThanhToan: true,
        mauBia: Colors.blue,
        ngayMua: DateTime(2026, 1, 1),
      ),
      DonHang(
        maHoaDon: 3,
        maDon: 'HD3',
        tenSach: 'Sách mới A',
        soLuong: 1,
        gia: 90000,
        daThanhToan: true,
        mauBia: Colors.orange,
        ngayMua: DateTime(2026, 5, 1),
      ),
      DonHang(
        maHoaDon: 3,
        maDon: 'HD3',
        tenSach: 'Sách mới B',
        soLuong: 2,
        gia: 120000,
        daThanhToan: true,
        mauBia: Colors.green,
        ngayMua: DateTime(2026, 5, 1),
      ),
    ];

    final grouped = groupOrdersByInvoice(orders);
    expect(grouped.map((e) => e.maDon).toList(), ['HD3', 'HD1']);
    expect(grouped.first.tongSoLuong, 3);
    expect(grouped.first.tongTien, 210000);

    await tester.pumpWidget(
      MaterialApp(home: LichSuMuaHangPage(orders: orders)),
    );

    // Chỉ hiện mã hóa đơn, chưa hiện tên sách ngoài danh sách.
    expect(find.text('HD3'), findsOneWidget);
    expect(find.text('HD1'), findsOneWidget);
    expect(find.text('Sách mới A'), findsNothing);

    // Nhấn HD3 -> hiển thị sách thuộc hóa đơn đó.
    await tester.tap(find.text('HD3'));
    await tester.pumpAndSettle();
    expect(find.text('Hóa đơn HD3'), findsOneWidget);
    expect(find.text('Sách mới A'), findsAtLeastNWidgets(1));
    expect(find.text('Sách mới B'), findsAtLeastNWidgets(1));
    expect(find.text('Sách cũ'), findsNothing);
  });
}
