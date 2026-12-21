import 'book_model.dart';

/// Trạng thái thanh toán của đơn hàng.
enum OrderPaymentStatus {
  paid('Đã thanh toán'),
  pending('Chưa thanh toán');

  const OrderPaymentStatus(this.label);
  final String label;
}

/// Tóm tắt đơn hàng gần nhất hiển thị trên header Trang chủ.
class OrderSummaryModel {
  const OrderSummaryModel({
    required this.orderCode,
    required this.itemCount,
    required this.totalPrice,
    required this.status,
    required this.progressStep,
  });

  final String orderCode;
  final int itemCount;
  final int totalPrice;
  final OrderPaymentStatus status;

  /// Bước giao hàng hiện tại: 0 = Đã đặt, 1 = Đã xác nhận, 2 = Đang giao, 3 = Hoàn thành.
  final int progressStep;

  String get formattedTotal => formatVnd(totalPrice);
  String get itemCountLabel => '$itemCount cuốn sách';

  /// Dữ liệu mẫu tạm thời; thay bằng API/Repository khi kết nối backend.
  static const OrderSummaryModel sample = OrderSummaryModel(
    orderCode: '#GS-89641',
    itemCount: 2,
    totalPrice: 214000,
    status: OrderPaymentStatus.paid,
    progressStep: 2,
  );
}
