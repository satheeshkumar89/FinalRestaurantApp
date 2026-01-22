import 'package:intl/intl.dart';

class OrderItemModel {
  final int id;
  final int menuItemId;
  final int quantity;
  final String price;
  final String? specialInstructions;

  OrderItemModel({
    required this.id,
    required this.menuItemId,
    required this.quantity,
    required this.price,
    this.specialInstructions,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      menuItemId: (json['menu_item_id'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      price: json['price']?.toString() ?? '0.00',
      specialInstructions: json['special_instructions'] as String?,
    );
  }
}

class OrderTimelineStepModel {
  final String title;
  final String subtitle;
  final String time;
  final bool isCompleted;
  final bool isCurrent;

  OrderTimelineStepModel({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.isCompleted,
    required this.isCurrent,
  });

  factory OrderTimelineStepModel.fromJson(Map<String, dynamic> json) {
    return OrderTimelineStepModel(
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      isCompleted: json['is_completed'] as bool? ?? false,
      isCurrent: json['is_current'] as bool? ?? false,
    );
  }
}

class OrderDetailsModel {
  final int orderId;
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String deliveryAddress;
  final String status;
  final String statusTitle;
  final String statusDescription;
  final int progressPercentage;
  final String estimatedArrivalTime;
  final List<OrderItemModel> items;
  final String? specialInstructions;
  final String subtotal;
  final String taxAmount;
  final String deliveryFee;
  final String discountAmount;
  final String totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final List<OrderTimelineStepModel> timeline;

  OrderDetailsModel({
    required this.orderId,
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryAddress,
    required this.status,
    required this.statusTitle,
    required this.statusDescription,
    required this.progressPercentage,
    required this.estimatedArrivalTime,
    required this.items,
    this.specialInstructions,
    required this.subtotal,
    required this.taxAmount,
    required this.deliveryFee,
    required this.discountAmount,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.timeline,
  });

  factory OrderDetailsModel.fromJson(Map<String, dynamic> json) {
    final status = json['status']?.toString() ?? '';

    return OrderDetailsModel(
      orderId: (json['order_id'] ?? json['id'] ?? 0) as int,
      orderNumber: json['order_number']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? '',
      customerPhone: json['customer_phone']?.toString() ?? '',
      deliveryAddress: json['delivery_address']?.toString() ?? '',
      status: status,
      statusTitle:
          json['status_title']?.toString() ?? _getDefaultStatusTitle(status),
      statusDescription: json['status_description']?.toString() ??
          _getDefaultStatusDescription(status),
      progressPercentage: (json['progress_percentage'] as num?)?.toInt() ??
          _getDefaultProgress(status),
      estimatedArrivalTime:
          json['estimated_arrival_time']?.toString() ?? '20-30 min',
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      specialInstructions: json['special_instructions'] as String?,
      subtotal: json['subtotal']?.toString() ??
          json['total_amount']?.toString() ??
          '0.00',
      taxAmount: json['tax_amount']?.toString() ?? '0.00',
      deliveryFee: json['delivery_fee']?.toString() ?? '0.00',
      discountAmount: json['discount_amount']?.toString() ?? '0.00',
      totalAmount: json['total_amount']?.toString() ?? '0.00',
      paymentMethod: json['payment_method']?.toString() ?? '',
      paymentStatus: json['payment_status']?.toString() ?? '',
      timeline: _parseTimeline(json['timeline'], status),
    );
  }

  static List<OrderTimelineStepModel> _parseTimeline(
      dynamic timelineJson, String currentStatus) {
    if (timelineJson is List) {
      return timelineJson
          .map(
              (e) => OrderTimelineStepModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else if (timelineJson is Map<String, dynamic>) {
      // Handle old Map format
      final List<OrderTimelineStepModel> steps = [];

      final createdAt = timelineJson['created_at']?.toString();
      final acceptedAt = timelineJson['accepted_at']?.toString();
      final preparingAt = timelineJson['preparing_at']?.toString();
      final readyAt = timelineJson['ready_at']?.toString();
      final pickedupAt = timelineJson['pickedup_at']?.toString();
      final deliveredAt = timelineJson['delivered_at']?.toString();

      void addStep(
          String title, String subtitle, String? time, String stepStatus) {
        if (time != null || _isStepPassed(currentStatus, stepStatus)) {
          steps.add(OrderTimelineStepModel(
            title: title,
            subtitle: subtitle,
            time: time != null ? _formatTime(time) : '',
            isCompleted: time != null,
            isCurrent: currentStatus.toLowerCase() == stepStatus.toLowerCase(),
          ));
        }
      }

      addStep('Ordered', 'Order placed successfully', createdAt, 'pending');
      addStep('Confirmed', 'Restaurant accepted your order', acceptedAt,
          'accepted');
      addStep(
          'Preparing', 'Chef is cooking your meal', preparingAt, 'preparing');
      addStep('Ready', 'Order is ready for pickup', readyAt, 'ready');
      addStep('Assigned', 'Partner assigned to your order', null, 'assigned');
      addStep('Hand Over', 'Food handed over to partner', null, 'handed_over');
      addStep('Arrived', 'Partner arrived at restaurant', null,
          'reached_restaurant');
      addStep('On the way', 'Partner is delivering your food', pickedupAt,
          'picked_up');
      addStep('Delivered', 'Enjoy your meal!', deliveredAt, 'delivered');

      return steps;
    }
    return [];
  }

  static bool _isStepPassed(String currentStatus, String stepStatus) {
    const order = [
      'pending',
      'accepted',
      'preparing',
      'ready',
      'assigned',
      'handed_over',
      'reached_restaurant',
      'picked_up',
      'delivered'
    ];
    final currentIndex = order.indexOf(currentStatus.toLowerCase());
    final stepIndex = order.indexOf(stepStatus.toLowerCase());
    return currentIndex >= stepIndex && stepIndex != -1;
  }

  static String _formatTime(String isoString) {
    try {
      final dt = DateTime.parse(isoString);
      return DateFormat('hh:mm a').format(dt);
    } catch (e) {
      return '';
    }
  }

  static String _getDefaultStatusTitle(String status) {
    switch (status.toLowerCase()) {
      case 'new':
      case 'pending':
        return 'Waiting for restaurant';
      case 'accepted':
        return 'Order Confirmed';
      case 'preparing':
        return 'Being prepared';
      case 'ready':
        return 'Food ready';
      case 'assigned':
        return 'Delivery assigned';
      case 'handed_over':
        return 'Handed over';
      case 'reached_restaurant':
        return 'Partner at Restaurant';
      case 'picked_up':
        return 'Picking up / On the way';
      case 'delivered':
        return 'Order Delivered';
      default:
        return 'Order Status';
    }
  }

  static String _getDefaultStatusDescription(String status) {
    switch (status.toLowerCase()) {
      case 'new':
      case 'pending':
        return 'Waiting for restaurant to accept';
      case 'accepted':
        return 'Restaurant has accepted your order';
      case 'preparing':
        return 'Your meal is being prepared';
      case 'ready':
        return 'Food is ready for pickup';
      case 'assigned':
        return 'Delivery partner assigned to your order';
      case 'handed_over':
        return 'Food handed over to partner';
      case 'reached_restaurant':
        return 'Partner has reached the restaurant';
      case 'picked_up':
        return 'Partner is on the way to you';
      case 'delivered':
        return 'Hope you enjoy your meal!';
      default:
        return '';
    }
  }

  static int _getDefaultProgress(String status) {
    switch (status.toLowerCase()) {
      case 'new':
      case 'pending':
        return 10;
      case 'accepted':
        return 20;
      case 'preparing':
        return 30;
      case 'ready':
        return 40;
      case 'assigned':
        return 50;
      case 'handed_over':
        return 60;
      case 'reached_restaurant':
        return 75;
      case 'picked_up':
        return 90;
      case 'delivered':
        return 100;
      default:
        return 0;
    }
  }
}
