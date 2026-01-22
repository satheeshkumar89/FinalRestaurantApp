import 'package:equatable/equatable.dart';

abstract class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load new orders
class LoadNewOrders extends OrdersEvent {
  const LoadNewOrders();
}

/// Event to load ongoing orders
class LoadOngoingOrders extends OrdersEvent {
  const LoadOngoingOrders();
}

/// Event to load completed orders
class LoadCompletedOrders extends OrdersEvent {
  const LoadCompletedOrders();
}

/// Event to load order details
class LoadOrderDetails extends OrdersEvent {
  final int orderId;
  const LoadOrderDetails(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

/// Event to refresh orders
class RefreshOrders extends OrdersEvent {
  const RefreshOrders();
}

/// Event to update order status
class UpdateOrderStatus extends OrdersEvent {
  final int orderId;
  final String action;
  final String? reason;

  const UpdateOrderStatus({
    required this.orderId,
    required this.action,
    this.reason,
  });

  @override
  List<Object?> get props => [orderId, action, reason];
}

/// Event to handover order to delivery partner
class HandoverOrder extends OrdersEvent {
  final int orderId;

  const HandoverOrder({required this.orderId});

  @override
  List<Object?> get props => [orderId];
}
