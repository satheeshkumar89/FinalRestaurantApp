import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load dashboard summary
class LoadDashboardSummary extends DashboardEvent {
  const LoadDashboardSummary();
}

/// Event to refresh dashboard
class RefreshDashboard extends DashboardEvent {
  const RefreshDashboard();
}

/// Event to toggle restaurant online/offline status
class ToggleRestaurantStatus extends DashboardEvent {
  const ToggleRestaurantStatus();
}
