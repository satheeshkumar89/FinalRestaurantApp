class MenuCategoryModel {
  final int id;
  final String name;
  final String? icon;
  final bool isActive;
  final int displayOrder;

  MenuCategoryModel({
    required this.id,
    required this.name,
    this.icon,
    required this.isActive,
    required this.displayOrder,
  });

  factory MenuCategoryModel.fromJson(Map<String, dynamic> json) {
    return MenuCategoryModel(
      id: (json['id'] is int)
          ? json['id'] as int
          : (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      icon: json['icon']?.toString(),
      isActive: json['is_active'] ?? true,
      displayOrder: (json['display_order'] is int)
          ? json['display_order'] as int
          : (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'is_active': isActive,
      'display_order': displayOrder,
    };
  }
}

class MenuItemModel {
  final int id;
  final String name;
  final String? description;
  final String price;
  final String discountPrice;
  final String? imageUrl;
  final int? categoryId;
  final MenuCategoryModel? category;
  final bool isVegetarian;
  final bool isAvailable;
  final int preparationTime;
  final String createdAt;

  MenuItemModel({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.discountPrice,
    this.imageUrl,
    this.categoryId,
    this.category,
    required this.isVegetarian,
    required this.isAvailable,
    required this.preparationTime,
    required this.createdAt,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: (json['id'] is int)
          ? json['id'] as int
          : (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      price: json['price']?.toString() ?? '0.00',
      discountPrice: json['discount_price']?.toString() ?? '0.00',
      imageUrl: json['image_url']?.toString(),
      categoryId: json['category_id'] != null
          ? ((json['category_id'] is int)
              ? json['category_id'] as int
              : (json['category_id'] as num?)?.toInt())
          : null,
      category: json['category'] != null
          ? MenuCategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      isVegetarian: json['is_vegetarian'] ?? false,
      isAvailable: json['is_available'] ?? true,
      preparationTime: (json['preparation_time'] is int)
          ? json['preparation_time'] as int
          : (json['preparation_time'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discount_price': discountPrice,
      'image_url': imageUrl,
      'category_id': categoryId,
      'category': category?.toJson(),
      'is_vegetarian': isVegetarian,
      'is_available': isAvailable,
      'preparation_time': preparationTime,
      'created_at': createdAt,
    };
  }
}

class CategoryGroupModel {
  final MenuCategoryModel? category;
  final List<MenuItemModel> items;
  final int itemCount;

  CategoryGroupModel({
    this.category,
    required this.items,
    required this.itemCount,
  });

  factory CategoryGroupModel.fromJson(Map<String, dynamic> json) {
    return CategoryGroupModel(
      category: json['category'] != null
          ? MenuCategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      items: (json['items'] as List<dynamic>?)
              ?.map((item) =>
                  MenuItemModel.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      itemCount: (json['item_count'] is int)
          ? json['item_count'] as int
          : (json['item_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category?.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'item_count': itemCount,
    };
  }
}

class MenuDataModel {
  final List<CategoryGroupModel> categories;
  final int totalCategories;
  final int totalItems;

  MenuDataModel({
    required this.categories,
    required this.totalCategories,
    required this.totalItems,
  });

  factory MenuDataModel.fromJson(Map<String, dynamic> json) {
    return MenuDataModel(
      categories: (json['categories'] as List<dynamic>?)
              ?.map((cat) =>
                  CategoryGroupModel.fromJson(cat as Map<String, dynamic>))
              .toList() ??
          [],
      totalCategories: (json['total_categories'] is int)
          ? json['total_categories'] as int
          : (json['total_categories'] as num?)?.toInt() ?? 0,
      totalItems: (json['total_items'] is int)
          ? json['total_items'] as int
          : (json['total_items'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categories': categories.map((cat) => cat.toJson()).toList(),
      'total_categories': totalCategories,
      'total_items': totalItems,
    };
  }
}
