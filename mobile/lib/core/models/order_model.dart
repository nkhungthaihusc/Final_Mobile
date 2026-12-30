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

  factory OrderSummaryModel.fromJson(Map<String, dynamic> json) {
    final isPaid = json['daMua'] == true;
    return OrderSummaryModel(
      orderCode: 'HD${json['maHoaDon'] ?? ''}',
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toInt() ?? 0,
      status: isPaid ? OrderPaymentStatus.paid : OrderPaymentStatus.pending,
      progressStep: isPaid ? 3 : 0,
    );
  }

  String get formattedTotal => formatVnd(totalPrice);
  String get itemCountLabel => '$itemCount cuốn sách';
}
