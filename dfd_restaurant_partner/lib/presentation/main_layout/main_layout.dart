import 'package:dfd_restaurant_partner/core/services/push_notification_service.dart';
import 'package:dfd_restaurant_partner/core/features/dashboard/bloc/dashboard_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:dfd_restaurant_partner/core/features/menu/bloc/menu_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/menu/bloc/menu_event.dart';
import 'package:dfd_restaurant_partner/core/features/menu/data/repositories/menu_repository.dart';
import 'package:dfd_restaurant_partner/core/network/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dfd_restaurant_partner/widgets/custom_bottom_bar.dart';
import 'package:dfd_restaurant_partner/presentation/dashboard_home/dashboard_home.dart';
import 'package:dfd_restaurant_partner/presentation/orders_management/orders_management.dart';
import 'package:dfd_restaurant_partner/presentation/menu_management/menu_management.dart';
import 'package:dfd_restaurant_partner/presentation/profile_screen/profile_screen.dart';

class MainLayout extends StatefulWidget {
  final int initialIndex;

  const MainLayout({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => DashboardBloc(
            dashboardRepository: DashboardRepository(
              apiClient: context.read<ApiClient>(),
            ),
            pushNotificationService: context.read<PushNotificationService>(),
          ),
        ),
        BlocProvider(
          create: (context) => MenuBloc(
            menuRepository: MenuRepository(
              apiClient: context.read<ApiClient>(),
            ),
          ),
        ),
      ],
      child: Builder(
        builder: (context) {
          final screens = [
            const DashboardHome(),
            const OrdersManagement(),
            const MenuManagement(),
            const ProfileScreen(),
          ];

          return Scaffold(
            body: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
            bottomNavigationBar: CustomBottomBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                _onBottomNavTap(index);
                // Refresh menu when Menu tab is selected
                if (index == 2) {
                  context.read<MenuBloc>().add(const LoadMenuItems());
                }
              },
            ),
          );
        },
      ),
    );
  }
}
