import 'package:dfd_restaurant_partner/core/features/dashboard/bloc/dashboard_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/dashboard/bloc/dashboard_event.dart';
import 'package:dfd_restaurant_partner/core/features/dashboard/bloc/dashboard_state.dart';
import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

import 'widgets/quick_action_card_widget.dart';
import 'widgets/status_toggle_widget.dart';
import 'widgets/summary_card_widget.dart';

/// Dashboard Home Screen - Central command center for restaurant partners
/// Provides real-time business overview and quick access to core functions
class DashboardHome extends StatefulWidget {
  const DashboardHome({super.key});

  @override
  State<DashboardHome> createState() => _DashboardHomeState();
}

class _DashboardHomeState extends State<DashboardHome> {
  bool _isOnline = false;

  @override
  void initState() {
    super.initState();
    // Load dashboard data on init
    context.read<DashboardBloc>().add(const LoadDashboardSummary());
  }

  Future<void> _handleRefresh() async {
    context.read<DashboardBloc>().add(const RefreshDashboard());
  }

  void _handleToggleStatus() {
    context.read<DashboardBloc>().add(const ToggleRestaurantStatus());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: theme.appBarTheme.elevation,
        title: Text(
          'Restaurant Partner',
          style: theme.appBarTheme.titleTextStyle,
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 4.w),
            child: StatusToggleWidget(
              isOnline: _isOnline,
              onChanged: (value) {
                _handleToggleStatus();
              },
            ),
          ),
        ],
      ),
      body: BlocConsumer<DashboardBloc, DashboardState>(
        listener: (context, state) {
          if (state is DashboardError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFE53E3E),
              ),
            );
          }

          if (state is StatusToggled) {
            setState(() {
              _isOnline = state.isOnline;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: state.isOnline
                    ? const Color(0xFF38A169)
                    : const Color(0xFF718096),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is DashboardLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is DashboardError && state is! DashboardRefreshing) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: theme.colorScheme.error,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Failed to load dashboard',
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    state.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 3.h),
                  ElevatedButton.icon(
                    onPressed: () {
                      context
                          .read<DashboardBloc>()
                          .add(const LoadDashboardSummary());
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final summary = state is DashboardLoaded
              ? state.summary
              : state is DashboardRefreshing
                  ? state.currentData
                  : null;

          if (summary == null) {
            return const Center(child: Text('No data available'));
          }

          return RefreshIndicator(
            onRefresh: _handleRefresh,
            color: theme.colorScheme.primary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Summary',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    SummaryCardWidget(
                      title: 'Total Orders',
                      value: summary.totalOrders.toString(),
                      subtitle: 'Today',
                      icon: Icons.shopping_bag_outlined,
                      iconColor: const Color(0xFF3182CE),
                      trend: summary.todayGrowth > 0
                          ? '+${summary.todayGrowth}%'
                          : null,
                      isPositiveTrend: summary.todayGrowth > 0,
                    ),
                    SizedBox(height: 2.h),
                    SummaryCardWidget(
                      title: 'Total Earnings',
                      value: '₹${summary.totalEarnings}',
                      subtitle: 'Today',
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: const Color(0xFF38A169),
                    ),
                    SizedBox(height: 2.h),
                    SummaryCardWidget(
                      title: 'Average Rating',
                      value: summary.avgRating,
                      subtitle: 'Based on reviews',
                      icon: Icons.star_outline,
                      iconColor: const Color(0xFFD69E2E),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      'Quick Actions',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 3.w,
                      crossAxisSpacing: 3.w,
                      childAspectRatio: 1.1,
                      children: [
                        QuickActionCardWidget(
                          label: 'Menu Management',
                          icon: Icons.restaurant_menu,
                          iconColor: const Color(0xFFE53E3E),
                          onTap: () {
                            Navigator.pushNamed(context, '/menu-management');
                          },
                        ),
                        QuickActionCardWidget(
                          label: 'Order History',
                          icon: Icons.history,
                          iconColor: const Color(0xFF3182CE),
                          onTap: () {
                            Navigator.pushNamed(context, '/orders-management');
                          },
                        ),
                        QuickActionCardWidget(
                          label: 'Earnings',
                          icon: Icons.payments,
                          iconColor: const Color(0xFF38A169),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Earnings feature coming soon'),
                              ),
                            );
                          },
                        ),
                        QuickActionCardWidget(
                          label: 'Support',
                          icon: Icons.support_agent,
                          iconColor: const Color(0xFFD69E2E),
                          badgeCount: 2,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Support feature coming soon'),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    SizedBox(height: 2.h),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'dashboard_add_item_fab',
        onPressed: () {
          Navigator.pushNamed(context, '/menu-management');
        },
        backgroundColor: theme.colorScheme.primary,
        icon: CustomIconWidget(
          iconName: Icons.add.codePoint.toString(),
          color: theme.colorScheme.onPrimary,
          size: 6.w,
        ),
        label: Text(
          'Add Item',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
