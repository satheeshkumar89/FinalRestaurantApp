import 'package:equatable/equatable.dart';
import '../data/models/dashboard_summary_model.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

/// Loading state
class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// Refreshing state (for pull-to-refresh)
class DashboardRefreshing extends DashboardState {
  final DashboardSummaryModel currentData;

  const DashboardRefreshing({required this.currentData});

  @override
  List<Object?> get props => [currentData];
}

/// Loaded state with data
class DashboardLoaded extends DashboardState {
  final DashboardSummaryModel summary;
  final String message;

  const DashboardLoaded({
    required this.summary,
    this.message = 'Dashboard loaded successfully',
  });

  @override
  List<Object?> get props => [summary, message];
}

/// Error state
class DashboardError extends DashboardState {
  final String message;
  final int? statusCode;

  const DashboardError({
    required this.message,
    this.statusCode,
  });

  @override
  List<Object?> get props => [message, statusCode];
}

/// Status toggled state
class StatusToggled extends DashboardState {
  final bool isOnline;
  final String message;
  final String restaurantName;

  const StatusToggled({
    required this.isOnline,
    required this.message,
    this.restaurantName = '',
  });

  @override
  List<Object?> get props => [isOnline, message, restaurantName];
}
