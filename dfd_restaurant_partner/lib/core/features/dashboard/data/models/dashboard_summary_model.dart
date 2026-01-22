class DashboardSummaryModel {
  final int totalOrders;
  final String totalEarnings;
  final String avgRating;
  final int todayGrowth;
  final List<QuickActionModel> quickAction;
  final int newOrdersCount;
  final int ongoingOrdersCount;
  final int restaurantId;

  DashboardSummaryModel({
    required this.totalOrders,
    required this.totalEarnings,
    required this.avgRating,
    required this.todayGrowth,
    required this.quickAction,
    required this.newOrdersCount,
    required this.ongoingOrdersCount,
    required this.restaurantId,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      totalOrders: (json['total_orders'] is int)
          ? json['total_orders'] as int
          : (json['total_orders'] as num?)?.toInt() ?? 0,
      totalEarnings: json['total_earnings']?.toString() ?? '0.00',
      avgRating: json['avg_rating']?.toString() ?? '0.00',
      todayGrowth: (json['today_growth'] is int)
          ? json['today_growth'] as int
          : (json['today_growth'] as num?)?.toInt() ?? 0,
      quickAction: (json['quick_action'] as List<dynamic>?)
              ?.map((item) =>
                  QuickActionModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      newOrdersCount: (json['new_orders_count'] is int)
          ? json['new_orders_count'] as int
          : (json['new_orders_count'] as num?)?.toInt() ?? 0,
      ongoingOrdersCount: (json['ongoing_orders_count'] is int)
          ? json['ongoing_orders_count'] as int
          : (json['ongoing_orders_count'] as num?)?.toInt() ?? 0,
      restaurantId: (json['restaurant_id'] is int)
          ? json['restaurant_id'] as int
          : (json['restaurant_id'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_orders': totalOrders,
      'total_earnings': totalEarnings,
      'avg_rating': avgRating,
      'today_growth': todayGrowth,
      'quick_action': quickAction.map((item) => item.toJson()).toList(),
      'new_orders_count': newOrdersCount,
      'ongoing_orders_count': ongoingOrdersCount,
      'restaurant_id': restaurantId,
    };
  }
}

class QuickActionModel {
  final String id;
  final String title;
  final String icon;
  final String route;

  QuickActionModel({
    required this.id,
    required this.title,
    required this.icon,
    required this.route,
  });

  factory QuickActionModel.fromJson(Map<String, dynamic> json) {
    return QuickActionModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      icon: json['icon'] ?? '',
      route: json['route'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'route': route,
    };
  }
}

class RestaurantStatusModel {
  final int restaurantId;
  final String restaurantName;
  final bool isOpen;
  final String status;

  RestaurantStatusModel({
    required this.restaurantId,
    required this.restaurantName,
    required this.isOpen,
    required this.status,
  });

  factory RestaurantStatusModel.fromJson(Map<String, dynamic> json) {
    return RestaurantStatusModel(
      restaurantId: (json['restaurant_id'] is int)
          ? json['restaurant_id'] as int
          : (json['restaurant_id'] as num?)?.toInt() ?? 0,
      restaurantName: json['restaurant_name']?.toString() ?? '',
      isOpen: json['is_open'] ?? false,
      status: json['status']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'restaurant_id': restaurantId,
      'restaurant_name': restaurantName,
      'is_open': isOpen,
      'status': status,
    };
  }
}
