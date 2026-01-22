import 'package:dfd_restaurant_partner/core/features/orders/bloc/orders_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/orders/bloc/orders_event.dart';
import 'package:dfd_restaurant_partner/core/features/orders/bloc/orders_state.dart';
import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

import 'widgets/new_order_modal_widget.dart';
import 'widgets/order_card_widget.dart';
import 'widgets/reject_reason_modal_widget.dart';

/// Orders Management screen for restaurant partner app
class OrdersManagement extends StatefulWidget {
  const OrdersManagement({super.key});

  @override
  State<OrdersManagement> createState() => _OrdersManagementState();
}

class _OrdersManagementState extends State<OrdersManagement>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';

  int _lastTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Load new orders initially
    context.read<OrdersBloc>().add(const LoadNewOrders());

    // Listen for tab changes
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      if (_lastTabIndex == _tabController.index) return;

      _lastTabIndex = _tabController.index;

      if (_tabController.index == 0) {
        context.read<OrdersBloc>().add(const LoadNewOrders());
      } else if (_tabController.index == 1) {
        context.read<OrdersBloc>().add(const LoadOngoingOrders());
      } else if (_tabController.index == 2) {
        context.read<OrdersBloc>().add(const LoadCompletedOrders());
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _formatTime(String createdAt) {
    try {
      final DateTime orderTime = DateTime.parse(createdAt);
      final Duration difference = DateTime.now().difference(orderTime);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes} mins ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} hours ago';
      } else {
        return '${difference.inDays} days ago';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  List<Map<String, dynamic>> _getFilteredOrders(
      List<Map<String, dynamic>> orders) {
    if (_searchQuery.isEmpty) return orders;

    return orders.where((order) {
      final orderId = order['id'].toString().toLowerCase();
      final customerName = order['customerName'].toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return orderId.contains(query) || customerName.contains(query);
    }).toList();
  }

  void _showNewOrderModal(Map<String, dynamic> order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => NewOrderModalWidget(
        order: order,
        onAccept: () {
          Navigator.pop(context);
          _acceptOrder(order);
        },
        onReject: () {
          Navigator.pop(context);
          _showRejectReasonModal(order);
        },
      ),
    );
  }

  void _showRejectReasonModal(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RejectReasonModalWidget(
        onReasonSelected: (reason) => _rejectOrder(order, reason),
      ),
    );
  }

  void _acceptOrder(Map<String, dynamic> order) {
    final theme = Theme.of(context);
    context.read<OrdersBloc>().add(UpdateOrderStatus(
          orderId: order['numericId'] as int,
          action: 'accept',
        ));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Accepting Order #${order['id']}...'),
        backgroundColor: theme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _rejectOrder(Map<String, dynamic> order, String reason) {
    context.read<OrdersBloc>().add(UpdateOrderStatus(
          orderId: order['numericId'] as int,
          action: 'reject',
          reason: reason,
        ));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Rejecting Order #${order['id']}...'),
        backgroundColor: const Color(0xFFE53E3E),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _callCustomer(Map<String, dynamic> order) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calling ${order['customerName']}...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _viewOrderDetails(Map<String, dynamic> order) {
    if (order['numericId'] != null) {
      Navigator.pushNamed(
        context,
        '/order-details-tracking',
        arguments: order['numericId'],
      );
    } else {
      // Fallback or error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot view details for this order')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: _buildAppBar(theme),
      body: Column(
        children: [
          _buildTabBar(theme),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // New Orders Tab - using BLoC
                BlocBuilder<OrdersBloc, OrdersState>(
                  builder: (context, state) {
                    if (state is OrdersLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is OrdersError) {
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
                              'Failed to load orders',
                              style: theme.textTheme.titleMedium,
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              state.message,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withOpacity(0.6),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 3.h),
                            ElevatedButton.icon(
                              onPressed: () {
                                context
                                    .read<OrdersBloc>()
                                    .add(const LoadNewOrders());
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    final ordersData = state is OrdersLoaded
                        ? state.newOrders
                        : state is OrdersRefreshing
                            ? state.newOrders
                            : null;

                    if (ordersData == null || ordersData.orders.isEmpty) {
                      return _buildEmptyState('new');
                    }

                    // Convert OrderModel to Map for compatibility with existing widgets
                    final newOrdersList = ordersData.orders.map((order) {
                      return {
                        'numericId': order.orderId,
                        'id': 'ORD${order.orderId.toString().padLeft(3, '0')}',
                        'status': order.status,
                        'itemsCount': order.itemCount,
                        'amount': double.tryParse(order.totalAmount) ?? 0.0,
                        'time': _formatTime(order.createdAt),
                        'paymentType':
                            order.paymentMethod == 'online' ? 'Online' : 'Cash',
                        'countdown': 45, // Default countdown
                        'items': [], // Will be fetched from order details API
                        'customerName':
                            'Customer', // Will be fetched from order details API
                        'customerPhone':
                            '', // Will be fetched from order details API
                      };
                    }).toList();

                    return _buildOrdersList(
                        _getFilteredOrders(newOrdersList), 'new');
                  },
                ),
                // Ongoing Orders Tab - using BLoC
                BlocBuilder<OrdersBloc, OrdersState>(
                  builder: (context, state) {
                    if (state is OrdersLoading && state is! OrdersLoaded) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // We don't show error here if we have other data loaded,
                    // unless it's specifically for this tab.
                    // For simplicity, we'll show error if state is Error and no data loaded.
                    if (state is OrdersError && state is! OrdersLoaded) {
                      return Center(child: Text(state.message));
                    }

                    final ordersData = state is OrdersLoaded
                        ? state.ongoingOrders
                        : state is OrdersRefreshing
                            ? state.ongoingOrders
                            : null;

                    if (ordersData == null || ordersData.orders.isEmpty) {
                      // If data is null/empty, check if we should show loading (initial load)
                      // But since we handle loading above, this means empty.
                      // However, we need to trigger load if it's the first time.
                      // This is better handled in tab listener.
                      return _buildEmptyState('ongoing');
                    }

                    // Convert OrderModel to Map
                    final ongoingOrdersList = ordersData.orders.map((order) {
                      return {
                        'numericId': order.orderId,
                        'id': 'ORD${order.orderId.toString().padLeft(3, '0')}',
                        'status': order.status,
                        'itemsCount': order.itemCount,
                        'amount': double.tryParse(order.totalAmount) ?? 0.0,
                        'time': _formatTime(order.createdAt),
                        'paymentType':
                            order.paymentMethod == 'online' ? 'Online' : 'Cash',
                        'countdown': 0, // No countdown for ongoing
                        'items': [],
                        'customerName': 'Customer',
                        'customerPhone': '',
                      };
                    }).toList();

                    return _buildOrdersList(
                        _getFilteredOrders(ongoingOrdersList), 'ongoing');
                  },
                ),
                // Completed Orders Tab - using BLoC
                BlocBuilder<OrdersBloc, OrdersState>(
                  builder: (context, state) {
                    if (state is OrdersLoading && state is! OrdersLoaded) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is OrdersError && state is! OrdersLoaded) {
                      return Center(child: Text(state.message));
                    }

                    final ordersData = state is OrdersLoaded
                        ? state.completedOrders
                        : state is OrdersRefreshing
                            ? state.completedOrders
                            : null;

                    if (ordersData == null || ordersData.orders.isEmpty) {
                      return _buildEmptyState('completed');
                    }

                    // Convert OrderModel to Map
                    final completedOrdersList = ordersData.orders.map((order) {
                      return {
                        'numericId': order.orderId,
                        'id': 'ORD${order.orderId.toString().padLeft(3, '0')}',
                        'status': order.status,
                        'itemsCount': order.itemCount,
                        'amount': double.tryParse(order.totalAmount) ?? 0.0,
                        'time': _formatTime(order.createdAt),
                        'paymentType':
                            order.paymentMethod == 'online' ? 'Online' : 'Cash',
                        'countdown': 0,
                        'items': [],
                        'customerName': 'Customer',
                        'customerPhone': '',
                      };
                    }).toList();

                    return _buildOrdersList(
                        _getFilteredOrders(completedOrdersList), 'completed');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: theme.appBarTheme.backgroundColor,
      elevation: 2,
      shadowColor: theme.colorScheme.shadow.withValues(alpha: 0.1),
      title: _isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Search by order ID or customer...',
                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                border: InputBorder.none,
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            )
          : Text(
              'Orders',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
      actions: [
        IconButton(
          onPressed: () {
            setState(() {
              _isSearching = !_isSearching;
              if (!_isSearching) {
                _searchController.clear();
                _searchQuery = '';
              }
            });
          },
          icon: CustomIconWidget(
            iconName: _isSearching ? 'close' : 'search',
            color: theme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        IconButton(
          onPressed: () => _showFilterOptions(),
          icon: CustomIconWidget(
            iconName: 'filter_list',
            color: theme.colorScheme.onSurface,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: theme.colorScheme.primary,
        unselectedLabelColor:
            theme.colorScheme.onSurface.withValues(alpha: 0.6),
        indicatorColor: theme.colorScheme.primary,
        indicatorWeight: 3,
        labelStyle: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(
            child: BlocBuilder<OrdersBloc, OrdersState>(
              builder: (context, state) {
                final ordersData = state is OrdersLoaded
                    ? state.newOrders
                    : state is OrdersRefreshing
                        ? state.newOrders
                        : null;

                final newOrdersCount = ordersData?.orders.length ?? 0;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('New'),
                    if (newOrdersCount > 0) ...[
                      SizedBox(width: 1.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 1.5.w, vertical: 0.3.h),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$newOrdersCount',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          Tab(
            child: BlocBuilder<OrdersBloc, OrdersState>(
              builder: (context, state) {
                final ordersData = state is OrdersLoaded
                    ? state.ongoingOrders
                    : state is OrdersRefreshing
                        ? state.ongoingOrders
                        : null;

                final ongoingOrdersCount = ordersData?.orders.length ?? 0;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Ongoing'),
                    if (ongoingOrdersCount > 0) ...[
                      SizedBox(width: 1.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 1.5.w, vertical: 0.3.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD69E2E),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$ongoingOrdersCount',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          const Tab(text: 'Completed'),
        ],
      ),
    );
  }

  Widget _buildOrdersList(List<Map<String, dynamic>> orders, String status) {
    if (orders.isEmpty) {
      return _buildEmptyState(status);
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (status == 'new') {
          context.read<OrdersBloc>().add(const LoadNewOrders());
        } else if (status == 'ongoing') {
          context.read<OrdersBloc>().add(const LoadOngoingOrders());
        } else if (status == 'completed') {
          context.read<OrdersBloc>().add(const LoadCompletedOrders());
        }
        // Wait for state to change or a small delay
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 1.h),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return OrderCardWidget(
            order: order,
            onTap: () => _viewOrderDetails(order),
            onAccept: status == 'new' ? () => _acceptOrder(order) : null,
            onReject:
                status == 'new' ? () => _showRejectReasonModal(order) : null,
            onCall: () => _callCustomer(order),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String status) {
    final theme = Theme.of(context);
    String message;
    String icon;

    switch (status) {
      case 'new':
        message = 'No new orders at the moment';
        icon = 'inbox';
        break;
      case 'ongoing':
        message = 'No ongoing orders';
        icon = 'hourglass_empty';
        break;
      case 'completed':
        message = 'No completed orders yet';
        icon = 'check_circle_outline';
        break;
      default:
        message = 'No orders found';
        icon = 'search_off';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: icon,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
            size: 64,
          ),
          SizedBox(height: 2.h),
          Text(
            message,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showFilterOptions() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(6.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Orders',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3.h),
                ListTile(
                  leading: CustomIconWidget(
                    iconName: 'calendar_today',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                  title: const Text('Date Range'),
                  trailing: CustomIconWidget(
                    iconName: 'chevron_right',
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    size: 24,
                  ),
                  onTap: () {},
                ),
                ListTile(
                  leading: CustomIconWidget(
                    iconName: 'attach_money',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                  title: const Text('Order Value'),
                  trailing: CustomIconWidget(
                    iconName: 'chevron_right',
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    size: 24,
                  ),
                  onTap: () {},
                ),
                ListTile(
                  leading: CustomIconWidget(
                    iconName: 'payment',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                  title: const Text('Payment Method'),
                  trailing: CustomIconWidget(
                    iconName: 'chevron_right',
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    size: 24,
                  ),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
