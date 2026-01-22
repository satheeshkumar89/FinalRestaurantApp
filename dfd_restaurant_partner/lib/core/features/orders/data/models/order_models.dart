class OrderModel {
  final int orderId;
  final int itemCount;
  final String totalAmount;
  final String createdAt;
  final String paymentMethod;
  final String status;

  OrderModel({
    required this.orderId,
    required this.itemCount,
    required this.totalAmount,
    required this.createdAt,
    required this.paymentMethod,
    required this.status,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      orderId: (json['order_id'] ?? json['id'] ?? 0) is int
          ? (json['order_id'] ?? json['id'] ?? 0) as int
          : ((json['order_id'] ?? json['id'] ?? 0) as num).toInt(),
      itemCount: (json['item_count'] is int)
          ? json['item_count'] as int
          : (json['item_count'] as num?)?.toInt() ?? 0,
      totalAmount: json['total_amount']?.toString() ?? '0.00',
      createdAt: json['created_at']?.toString() ?? '',
      paymentMethod: json['payment_method']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'item_count': itemCount,
      'total_amount': totalAmount,
      'created_at': createdAt,
      'payment_method': paymentMethod,
      'status': status,
    };
  }
}

class OrdersDataModel {
  final List<OrderModel> orders;

  OrdersDataModel({required this.orders});

  factory OrdersDataModel.fromJson(dynamic json) {
    if (json is List) {
      return OrdersDataModel(
        orders: json
            .map((order) => OrderModel.fromJson(order as Map<String, dynamic>))
            .toList(),
      );
    } else if (json is Map<String, dynamic>) {
      return OrdersDataModel(
        orders: (json['orders'] as List<dynamic>?)
                ?.map((order) =>
                    OrderModel.fromJson(order as Map<String, dynamic>))
                .toList() ??
            [],
      );
    }
    return OrdersDataModel(orders: []);
  }

  Map<String, dynamic> toJson() {
    return {
      'orders': orders.map((order) => order.toJson()).toList(),
    };
  }
}
