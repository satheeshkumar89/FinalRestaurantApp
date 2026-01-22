import 'dart:async';
import 'package:dfd_restaurant_partner/core/features/orders/data/models/order_models.dart';
import 'package:dfd_restaurant_partner/core/network/api_exception.dart';
import 'package:dfd_restaurant_partner/core/services/push_notification_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/orders_repository.dart';
import 'orders_event.dart';
import 'orders_state.dart';

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final OrdersRepository _ordersRepository;
  final PushNotificationService _pushNotificationService;
  StreamSubscription? _notificationSubscription;
  // track in-flight requests to prevent "2time call"
  final Set<String> _loadingEvents = {};

  OrdersBloc({
    required OrdersRepository ordersRepository,
    required PushNotificationService pushNotificationService,
  })  : _ordersRepository = ordersRepository,
        _pushNotificationService = pushNotificationService,
        super(const OrdersInitial()) {
    // Listen to notification events
    _notificationSubscription =
        _pushNotificationService.onNotificationEvent.listen((event) async {
      print('🔔 OrdersBloc: Received Notification Event: $event');
      final type = event['type']?.toString();

      if (type == 'new_order' || type == 'order_update') {
        print(
            '🔄 OrdersBloc: Triggering refresh for type: $type (with 1s delay)');

        // Wait a small bit to ensure backend has finished its job (race condition prevention)
        await Future.delayed(const Duration(seconds: 1));

        // Refresh everything to ensure UI is in sync
        add(const LoadNewOrders());
        add(const LoadOngoingOrders());
        add(const LoadCompletedOrders());

        // Refresh details if an order is currently open
        if (state is OrdersLoaded) {
          final loadedState = state as OrdersLoaded;
          if (loadedState.selectedOrder != null) {
            print(
                '🔄 OrdersBloc: Refreshing details for order: ${loadedState.selectedOrder!.orderId}');
            add(LoadOrderDetails(loadedState.selectedOrder!.orderId));
          }
        }
      } else {
        print('⚠️ OrdersBloc: Unknown notification type: $type');
      }
    });

    bool _isLoading(String eventName) => _loadingEvents.contains(eventName);
    void _setLoading(String eventName) => _loadingEvents.add(eventName);
    void _clearLoading(String eventName) => _loadingEvents.remove(eventName);

    // Handle load new orders event
    on<LoadNewOrders>((event, emit) async {
      if (_isLoading('LoadNewOrders')) return;
      _setLoading('LoadNewOrders');
      try {
        await _onLoadNewOrders(event, emit);
      } finally {
        _clearLoading('LoadNewOrders');
      }
    });

    // Handle load ongoing orders event
    on<LoadOngoingOrders>((event, emit) async {
      if (_isLoading('LoadOngoingOrders')) return;
      _setLoading('LoadOngoingOrders');
      try {
        await _onLoadOngoingOrders(event, emit);
      } finally {
        _clearLoading('LoadOngoingOrders');
      }
    });

    // Handle load completed orders event
    on<LoadCompletedOrders>((event, emit) async {
      if (_isLoading('LoadCompletedOrders')) return;
      _setLoading('LoadCompletedOrders');
      try {
        await _onLoadCompletedOrders(event, emit);
      } finally {
        _clearLoading('LoadCompletedOrders');
      }
    });

    // Handle load order details event
    on<LoadOrderDetails>((event, emit) async {
      final key = 'LoadOrderDetails_${event.orderId}';
      if (_isLoading(key)) return;
      _setLoading(key);
      try {
        await _onLoadOrderDetails(event, emit);
      } finally {
        _clearLoading(key);
      }
    });

    // Handle refresh orders event
    on<RefreshOrders>(_onRefreshOrders);

    // Handle update order status event
    on<UpdateOrderStatus>((event, emit) async {
      final key = 'UpdateOrderStatus_${event.orderId}';
      if (_isLoading(key)) return;
      _setLoading(key);
      try {
        await _onUpdateOrderStatus(event, emit);
      } finally {
        _clearLoading(key);
      }
    });

    // Handle handover order event
    on<HandoverOrder>((event, emit) async {
      final key = 'HandoverOrder_${event.orderId}';
      if (_isLoading(key)) return;
      _setLoading(key);
      try {
        await _onHandoverOrder(event, emit);
      } finally {
        _clearLoading(key);
      }
    });
  }

  // Helper to get current state data or empty
  OrdersDataModel _getEmptyData() => OrdersDataModel(orders: []);

  @override
  Future<void> close() {
    _notificationSubscription?.cancel();
    return super.close();
  }

  // Load new orders handler
  Future<void> _onLoadNewOrders(
    LoadNewOrders event,
    Emitter<OrdersState> emit,
  ) async {
    OrdersDataModel ongoing = _getEmptyData();
    OrdersDataModel completed = _getEmptyData();

    if (state is OrdersLoaded) {
      ongoing = (state as OrdersLoaded).ongoingOrders;
      completed = (state as OrdersLoaded).completedOrders;
    }

    emit(const OrdersLoading());

    try {
      final response = await _ordersRepository.getNewOrders();

      if (response.success && response.data != null) {
        if (state is OrdersLoaded) {
          emit((state as OrdersLoaded).copyWith(
            newOrders: response.data!,
            message: response.message,
          ));
        } else {
          emit(OrdersLoaded(
            newOrders: response.data!,
            ongoingOrders: ongoing,
            completedOrders: completed,
            message: response.message,
          ));
        }
      } else {
        emit(OrdersError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(OrdersError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(OrdersError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Load ongoing orders handler
  Future<void> _onLoadOngoingOrders(
    LoadOngoingOrders event,
    Emitter<OrdersState> emit,
  ) async {
    OrdersDataModel newOrders = _getEmptyData();
    OrdersDataModel completed = _getEmptyData();

    if (state is OrdersLoaded) {
      newOrders = (state as OrdersLoaded).newOrders;
      completed = (state as OrdersLoaded).completedOrders;
    }

    if (state is! OrdersLoaded) {
      emit(const OrdersLoading());
    }

    try {
      final response = await _ordersRepository.getOngoingOrders();

      if (response.success && response.data != null) {
        if (state is OrdersLoaded) {
          emit((state as OrdersLoaded).copyWith(
            ongoingOrders: response.data!,
            message: response.message,
          ));
        } else {
          emit(OrdersLoaded(
            newOrders: newOrders,
            ongoingOrders: response.data!,
            completedOrders: completed,
            message: response.message,
          ));
        }
      } else {
        if (state is! OrdersLoaded) {
          emit(OrdersError(message: response.message));
        }
      }
    } on ApiException catch (e) {
      if (state is! OrdersLoaded) {
        emit(OrdersError(
          message: e.message,
          statusCode: e.statusCode,
        ));
      }
    } catch (e) {
      if (state is! OrdersLoaded) {
        emit(OrdersError(
          message: 'An unexpected error occurred: ${e.toString()}',
        ));
      }
    }
  }

  // Load completed orders handler
  Future<void> _onLoadCompletedOrders(
    LoadCompletedOrders event,
    Emitter<OrdersState> emit,
  ) async {
    OrdersDataModel newOrders = _getEmptyData();
    OrdersDataModel ongoing = _getEmptyData();

    if (state is OrdersLoaded) {
      newOrders = (state as OrdersLoaded).newOrders;
      ongoing = (state as OrdersLoaded).ongoingOrders;
    }

    if (state is! OrdersLoaded) {
      emit(const OrdersLoading());
    }

    try {
      final response = await _ordersRepository.getCompletedOrders();

      if (response.success && response.data != null) {
        if (state is OrdersLoaded) {
          emit((state as OrdersLoaded).copyWith(
            completedOrders: response.data!,
            message: response.message,
          ));
        } else {
          emit(OrdersLoaded(
            newOrders: newOrders,
            ongoingOrders: ongoing,
            completedOrders: response.data!,
            message: response.message,
          ));
        }
      } else {
        if (state is! OrdersLoaded) {
          emit(OrdersError(message: response.message));
        }
      }
    } on ApiException catch (e) {
      if (state is! OrdersLoaded) {
        emit(OrdersError(
          message: e.message,
          statusCode: e.statusCode,
        ));
      }
    } catch (e) {
      if (state is! OrdersLoaded) {
        emit(OrdersError(
          message: 'An unexpected error occurred: ${e.toString()}',
        ));
      }
    }
  }

  // Load order details handler
  Future<void> _onLoadOrderDetails(
    LoadOrderDetails event,
    Emitter<OrdersState> emit,
  ) async {
    OrdersDataModel newOrders = _getEmptyData();
    OrdersDataModel ongoing = _getEmptyData();
    OrdersDataModel completed = _getEmptyData();

    if (state is OrdersLoaded) {
      final loaded = state as OrdersLoaded;
      newOrders = loaded.newOrders;
      ongoing = loaded.ongoingOrders;
      completed = loaded.completedOrders;

      emit(loaded.copyWith(isDetailsLoading: true));
    } else {
      emit(OrdersLoaded(
        newOrders: newOrders,
        ongoingOrders: ongoing,
        completedOrders: completed,
        isDetailsLoading: true,
      ));
    }

    try {
      final response = await _ordersRepository.getOrderDetails(event.orderId);

      if (response.success && response.data != null) {
        if (state is OrdersLoaded) {
          emit((state as OrdersLoaded).copyWith(
            selectedOrder: response.data!,
            isDetailsLoading: false,
          ));
        } else {
          emit(OrdersLoaded(
            newOrders: newOrders,
            ongoingOrders: ongoing,
            completedOrders: completed,
            selectedOrder: response.data!,
            isDetailsLoading: false,
          ));
        }
      } else {
        if (state is OrdersLoaded) {
          emit((state as OrdersLoaded).copyWith(
            isDetailsLoading: false,
            message: response.message,
          ));
        } else {
          emit(OrdersError(message: response.message));
        }
      }
    } on ApiException catch (e) {
      if (state is OrdersLoaded) {
        emit((state as OrdersLoaded).copyWith(
          isDetailsLoading: false,
          message: e.message,
        ));
      } else {
        emit(OrdersError(
          message: e.message,
          statusCode: e.statusCode,
        ));
      }
    } catch (e) {
      if (state is OrdersLoaded) {
        emit((state as OrdersLoaded).copyWith(
          isDetailsLoading: false,
          message: 'An unexpected error occurred: ${e.toString()}',
        ));
      } else {
        emit(OrdersError(
          message: 'An unexpected error occurred: ${e.toString()}',
        ));
      }
    }
  }

  // Refresh orders handler
  Future<void> _onRefreshOrders(
    RefreshOrders event,
    Emitter<OrdersState> emit,
  ) async {
    OrdersDataModel newOrders = _getEmptyData();
    OrdersDataModel ongoing = _getEmptyData();
    OrdersDataModel completed = _getEmptyData();

    if (state is OrdersLoaded) {
      final loaded = state as OrdersLoaded;
      newOrders = loaded.newOrders;
      ongoing = loaded.ongoingOrders;
      completed = loaded.completedOrders;

      emit(OrdersRefreshing(
        newOrders: newOrders,
        ongoingOrders: ongoing,
        completedOrders: completed,
      ));
    } else {
      emit(const OrdersLoading());
    }

    try {
      final response = await _ordersRepository.getNewOrders();

      if (response.success && response.data != null) {
        emit(OrdersLoaded(
          newOrders: response.data!,
          ongoingOrders: ongoing,
          completedOrders: completed,
          message: response.message,
        ));
      } else {
        emit(OrdersError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(OrdersError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(OrdersError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Update order status handler
  Future<void> _onUpdateOrderStatus(
    UpdateOrderStatus event,
    Emitter<OrdersState> emit,
  ) async {
    if (state is! OrdersLoaded) return;

    final currentState = state as OrdersLoaded;
    emit(currentState.copyWith(isDetailsLoading: true));

    try {
      final response = await _ordersRepository.updateOrderStatus(
        event.orderId,
        event.action,
        reason: event.reason,
      );

      if (response.success && response.data != null) {
        emit(currentState.copyWith(
          selectedOrder: response.data!,
          isDetailsLoading: false,
          message: response.message,
        ));

        if (event.action == 'accept') {
          add(const LoadNewOrders());
          add(const LoadOngoingOrders());
        } else if (event.action == 'reject') {
          add(const LoadNewOrders());
        } else if (event.action == 'delivered') {
          add(const LoadOngoingOrders());
          add(const LoadCompletedOrders());
        } else {
          add(const LoadOngoingOrders());
        }
      } else {
        emit(currentState.copyWith(
          isDetailsLoading: false,
          message: response.message,
        ));
      }
    } on ApiException catch (e) {
      emit(currentState.copyWith(
        isDetailsLoading: false,
        message: e.message,
      ));
    } catch (e) {
      emit(currentState.copyWith(
        isDetailsLoading: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Handover order handler
  Future<void> _onHandoverOrder(
    HandoverOrder event,
    Emitter<OrdersState> emit,
  ) async {
    if (state is! OrdersLoaded) return;

    final currentState = state as OrdersLoaded;
    emit(currentState.copyWith(isDetailsLoading: true));

    try {
      final response = await _ordersRepository.handoverOrder(event.orderId);

      if (response.success && response.data != null) {
        emit(currentState.copyWith(
          selectedOrder: response.data!,
          isDetailsLoading: false,
          message: response.message,
        ));

        // Refresh ongoing and completed orders after handover
        add(const LoadOngoingOrders());
        add(const LoadCompletedOrders());
      } else {
        emit(currentState.copyWith(
          isDetailsLoading: false,
          message: response.message,
        ));
      }
    } on ApiException catch (e) {
      emit(currentState.copyWith(
        isDetailsLoading: false,
        message: e.message,
      ));
    } catch (e) {
      emit(currentState.copyWith(
        isDetailsLoading: false,
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }
}
