import 'dart:async';
import 'package:dfd_restaurant_partner/core/network/api_exception.dart';
import 'package:dfd_restaurant_partner/core/services/push_notification_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/dashboard_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository _dashboardRepository;
  final PushNotificationService _pushNotificationService;
  StreamSubscription? _notificationSubscription;

  DashboardBloc({
    required DashboardRepository dashboardRepository,
    required PushNotificationService pushNotificationService,
  })  : _dashboardRepository = dashboardRepository,
        _pushNotificationService = pushNotificationService,
        super(const DashboardInitial()) {
    // Listen to notification events
    _notificationSubscription =
        _pushNotificationService.onNotificationEvent.listen((event) async {
      print('🔔 DashboardBloc: Received Notification Event: $event');
      final type = event['type']?.toString();

      if (type == 'new_order' || type == 'order_update') {
        print(
            '🔄 DashboardBloc: Triggering refresh for type: $type (with 1s delay)');

        // Wait a small bit to ensure backend has finished its job
        await Future.delayed(const Duration(seconds: 1));

        add(const RefreshDashboard());
      }
    });

    // Handle load dashboard summary event
    on<LoadDashboardSummary>(_onLoadDashboardSummary);

    // Handle refresh dashboard event
    on<RefreshDashboard>(_onRefreshDashboard);

    // Handle toggle restaurant status event
    on<ToggleRestaurantStatus>(_onToggleRestaurantStatus);
  }

  // Load dashboard summary handler
  Future<void> _onLoadDashboardSummary(
    LoadDashboardSummary event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());

    try {
      final response = await _dashboardRepository.getTodaySummary();

      if (response.success && response.data != null) {
        emit(DashboardLoaded(
          summary: response.data!,
          message: response.message,
        ));
      } else {
        emit(DashboardError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(DashboardError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(DashboardError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Refresh dashboard handler
  Future<void> _onRefreshDashboard(
    RefreshDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    // If we have current data, show refreshing state
    if (state is DashboardLoaded) {
      emit(DashboardRefreshing(
        currentData: (state as DashboardLoaded).summary,
      ));
    } else {
      emit(const DashboardLoading());
    }

    try {
      final response = await _dashboardRepository.refreshDashboard();

      if (response.success && response.data != null) {
        emit(DashboardLoaded(
          summary: response.data!,
          message: response.message,
        ));
      } else {
        emit(DashboardError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(DashboardError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(DashboardError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Toggle restaurant status handler
  Future<void> _onToggleRestaurantStatus(
    ToggleRestaurantStatus event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final response = await _dashboardRepository.toggleStatus();

      if (response.success && response.data != null) {
        // Emit status toggled for UI feedback
        emit(StatusToggled(
          isOnline: response.data!.isOpen,
          message: response.message,
          restaurantName: response.data!.restaurantName,
        ));

        // Reload dashboard to keep data visible
        final dashboardResponse = await _dashboardRepository.getTodaySummary();
        if (dashboardResponse.success && dashboardResponse.data != null) {
          emit(DashboardLoaded(
            summary: dashboardResponse.data!,
            message: dashboardResponse.message,
          ));
        }
      } else {
        emit(DashboardError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(DashboardError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(DashboardError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  @override
  Future<void> close() {
    _notificationSubscription?.cancel();
    return super.close();
  }
}
