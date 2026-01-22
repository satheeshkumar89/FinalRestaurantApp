import 'package:equatable/equatable.dart';
import 'package:dfd_restaurant_partner/core/features/orders/data/models/order_details_model.dart';
import '../data/models/order_models.dart';

abstract class OrdersState extends Equatable {
  const OrdersState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class OrdersInitial extends OrdersState {
  const OrdersInitial();
}

/// Loading state
class OrdersLoading extends OrdersState {
  const OrdersLoading();
}

/// Refreshing state (for pull-to-refresh)
class OrdersRefreshing extends OrdersState {
  final OrdersDataModel newOrders;
  final OrdersDataModel ongoingOrders;
  final OrdersDataModel completedOrders;

  const OrdersRefreshing({
    required this.newOrders,
    required this.ongoingOrders,
    required this.completedOrders,
  });

  @override
  List<Object?> get props => [newOrders, ongoingOrders, completedOrders];
}

/// Loaded state with data
class OrdersLoaded extends OrdersState {
  final OrdersDataModel newOrders;
  final OrdersDataModel ongoingOrders;
  final OrdersDataModel completedOrders;
  final OrderDetailsModel? selectedOrder;
  final bool isDetailsLoading;
  final String message;

  const OrdersLoaded({
    required this.newOrders,
    required this.ongoingOrders,
    required this.completedOrders,
    this.selectedOrder,
    this.isDetailsLoading = false,
    this.message = 'Orders loaded successfully',
  });

  @override
  List<Object?> get props => [
        newOrders,
        ongoingOrders,
        completedOrders,
        selectedOrder,
        isDetailsLoading,
        message,
      ];

  OrdersLoaded copyWith({
    OrdersDataModel? newOrders,
    OrdersDataModel? ongoingOrders,
    OrdersDataModel? completedOrders,
    OrderDetailsModel? selectedOrder,
    bool? isDetailsLoading,
    String? message,
  }) {
    return OrdersLoaded(
      newOrders: newOrders ?? this.newOrders,
      ongoingOrders: ongoingOrders ?? this.ongoingOrders,
      completedOrders: completedOrders ?? this.completedOrders,
      selectedOrder: selectedOrder ?? this.selectedOrder,
      isDetailsLoading: isDetailsLoading ?? this.isDetailsLoading,
      message: message ?? this.message,
    );
  }
}

/// Error state
class OrdersError extends OrdersState {
  final String message;
  final int? statusCode;

  const OrdersError({
    required this.message,
    this.statusCode,
  });

  @override
  List<Object?> get props => [message, statusCode];
}
