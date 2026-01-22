import 'package:dfd_restaurant_partner/widgets/custom_app_bar.dart';
import 'package:dfd_restaurant_partner/widgets/custom_bottom_bar.dart';
import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'widgets/customer_info_card.dart';
import 'widgets/order_items_list.dart';
import 'widgets/order_summary_card.dart';
import 'widgets/status_tracking_timeline.dart';

/// Order Details & Tracking Screen
/// Provides comprehensive order information with real-time status tracking
import 'package:dfd_restaurant_partner/core/features/orders/bloc/orders_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/orders/bloc/orders_event.dart';
import 'package:dfd_restaurant_partner/core/features/orders/bloc/orders_state.dart';
import 'package:dfd_restaurant_partner/core/features/orders/data/models/order_details_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

class OrderDetailsTracking extends StatefulWidget {
  const OrderDetailsTracking({super.key});

  @override
  State<OrderDetailsTracking> createState() => _OrderDetailsTrackingState();
}

class _OrderDetailsTrackingState extends State<OrderDetailsTracking> {
  int _currentBottomNavIndex = 1;
  int? _orderId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int && _orderId != args) {
      _orderId = args;
      context.read<OrdersBloc>().add(LoadOrderDetails(_orderId!));
    }
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _currentBottomNavIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushNamed(context, '/dashboard-home');
        break;
      case 1:
        Navigator.pushNamed(context, '/orders-management');
        break;
      case 2:
        Navigator.pushNamed(context, '/menu-management');
        break;
      case 3:
        Navigator.pushNamed(context, '/dashboard-home');
        break;
      case 4:
        Navigator.pushNamed(context, '/dashboard-home');
        break;
    }
  }

  // Helper to map model to widget expected format
  Map<String, dynamic> _mapOrderToWidgetData(OrderDetailsModel order) {
    return {
      'orderId': order.orderNumber,
      'customerName': order.customerName,
      'customerPhone': order.customerPhone,
      'deliveryAddress': order.deliveryAddress,
      'currentStatus': order.status,
      'items': order.items
          .map((item) => {
                'name': 'Item #${item.menuItemId}',
                'quantity': item.quantity,
                'price': double.tryParse(item.price) ?? 0.0,
                'isVeg': false,
                'specialInstructions': item.specialInstructions,
              })
          .toList(),
      'subtotal': double.tryParse(order.subtotal) ?? 0.0,
      'taxes': double.tryParse(order.taxAmount) ?? 0.0,
      'deliveryFee': double.tryParse(order.deliveryFee) ?? 0.0,
      'total': double.tryParse(order.totalAmount) ?? 0.0,
      'paymentMethod': order.paymentMethod,
    };
  }

  // Helper to check if status can be updated
  bool _canUpdateStatus(String currentStatus) {
    final status = currentStatus.toLowerCase();
    return status != 'delivered' &&
        status != 'rejected' &&
        status != 'cancelled' &&
        status != 'handed_over' &&
        status != 'reached_restaurant' &&
        status != 'picked_up';
  }

  String _getNextStatusLabel(String currentStatus) {
    switch (currentStatus.toLowerCase()) {
      case 'new':
      case 'pending':
        return 'Accept Order';
      case 'accepted':
        return 'Mark as Preparing';
      case 'preparing':
        return 'Ready for Pickup';
      case 'ready':
      case 'assigned':
        return 'Hand Over to Delivery Partner';
      default:
        return 'Update Status';
    }
  }

  String _getNextAction(String currentStatus) {
    switch (currentStatus.toLowerCase()) {
      case 'new':
      case 'pending':
        return 'accept';
      case 'accepted':
        return 'preparing';
      case 'preparing':
        return 'ready';
      case 'ready':
      case 'assigned':
        return 'handover';
      default:
        return '';
    }
  }

  void _updateOrderStatus(String currentStatus) {
    if (_orderId == null) return;

    final action = _getNextAction(currentStatus);
    if (action.isEmpty) return;

    if (action == 'handover') {
      context.read<OrdersBloc>().add(HandoverOrder(orderId: _orderId!));
    } else {
      context.read<OrdersBloc>().add(UpdateOrderStatus(
            orderId: _orderId!,
            action: action,
          ));
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not launch dialer'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'Order Details',
        showBackButton: true,
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: theme.colorScheme.onSurface,
              size: 6.w,
            ),
            onPressed: () {
              if (_orderId != null) {
                context.read<OrdersBloc>().add(LoadOrderDetails(_orderId!));
              }
            },
          ),
          IconButton(
            icon: CustomIconWidget(
              iconName: 'more_vert',
              color: theme.colorScheme.onSurface,
              size: 6.w,
            ),
            onPressed: () {
              _showOrderOptions(context);
            },
          ),
        ],
      ),
      body: BlocBuilder<OrdersBloc, OrdersState>(
        builder: (context, state) {
          if (state is OrdersLoaded) {
            if (state.isDetailsLoading && state.selectedOrder == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.selectedOrder == null) {
              return const Center(child: Text('Order not found'));
            }

            final orderData = _mapOrderToWidgetData(state.selectedOrder!);
            final currentStatus = state.selectedOrder!.status;

            return Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    if (_orderId != null) {
                      context
                          .read<OrdersBloc>()
                          .add(LoadOrderDetails(_orderId!));
                      await Future.delayed(const Duration(milliseconds: 500));
                    }
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(
                      left: 4.w,
                      right: 4.w,
                      top: 2.h,
                      bottom: 12.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomerInfoCard(orderData: orderData),
                        SizedBox(height: 2.h),
                        StatusTrackingTimeline(
                          statusTitle: state.selectedOrder!.statusTitle,
                          statusDescription:
                              state.selectedOrder!.statusDescription,
                          progressPercentage:
                              state.selectedOrder!.progressPercentage,
                          estimatedArrivalTime:
                              state.selectedOrder!.estimatedArrivalTime,
                          timeline: state.selectedOrder!.timeline,
                        ),
                        SizedBox(height: 2.h),
                        OrderItemsList(
                          items:
                              orderData['items'] as List<Map<String, dynamic>>,
                        ),
                        SizedBox(height: 2.h),
                        OrderSummaryCard(orderData: orderData),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _buildBottomActionBar(
                    theme,
                    currentStatus,
                    orderData['customerPhone'] as String,
                    isLoading: state.isDetailsLoading,
                  ),
                ),
              ],
            );
          } else if (state is OrdersError) {
            return Center(child: Text(state.message));
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: _currentBottomNavIndex,
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildBottomActionBar(
      ThemeData theme, String currentStatus, String customerPhone,
      {bool isLoading = false}) {
    if (!_canUpdateStatus(currentStatus)) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.08),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed:
                  isLoading ? null : () => _updateOrderStatus(currentStatus),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 1.8.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: isLoading
                  ? SizedBox(
                      height: 2.h,
                      width: 2.h,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.onPrimary),
                      ),
                    )
                  : Text(
                      _getNextStatusLabel(currentStatus),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
            ),
          ),
          SizedBox(width: 3.w),
          OutlinedButton(
            onPressed: () {
              _makePhoneCall(customerPhone);
            },
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.all(1.8.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: CustomIconWidget(
              iconName: 'call',
              color: theme.colorScheme.primary,
              size: 6.w,
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderOptions(BuildContext context) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'print',
                color: theme.colorScheme.onSurface,
                size: 6.w,
              ),
              title: Text(
                'Print Order',
                style: theme.textTheme.bodyLarge,
              ),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Printing order...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                color: theme.colorScheme.onSurface,
                size: 6.w,
              ),
              title: Text(
                'Share Order Details',
                style: theme.textTheme.bodyLarge,
              ),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sharing order details...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'report_problem',
                color: const Color(0xFFE53E3E),
                size: 6.w,
              ),
              title: Text(
                'Report Issue',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFFE53E3E),
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Opening issue report...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}
