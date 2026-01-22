import 'package:equatable/equatable.dart';
import '../data/models/menu_models.dart';

abstract class MenuState extends Equatable {
  const MenuState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class MenuInitial extends MenuState {
  const MenuInitial();
}

/// Loading state
class MenuLoading extends MenuState {
  const MenuLoading();
}

/// Refreshing state (for pull-to-refresh)
class MenuRefreshing extends MenuState {
  final MenuDataModel currentData;

  const MenuRefreshing({required this.currentData});

  @override
  List<Object?> get props => [currentData];
}

/// Loaded state with data
class MenuLoaded extends MenuState {
  final MenuDataModel menuData;
  final List<MenuCategoryModel>? categories;
  final String message;

  const MenuLoaded({
    required this.menuData,
    this.categories,
    this.message = 'Menu loaded successfully',
  });

  MenuLoaded copyWith({
    MenuDataModel? menuData,
    List<MenuCategoryModel>? categories,
    String? message,
  }) {
    return MenuLoaded(
      menuData: menuData ?? this.menuData,
      categories: categories ?? this.categories,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [menuData, categories, message];
}

/// Item availability toggled
class ItemAvailabilityToggled extends MenuState {
  final MenuItemModel item;
  final String message;

  const ItemAvailabilityToggled({
    required this.item,
    required this.message,
  });

  @override
  List<Object?> get props => [item, message];
}

/// Item added state
class ItemAdded extends MenuState {
  final MenuItemModel item;
  final String message;

  const ItemAdded({
    required this.item,
    required this.message,
  });

  @override
  List<Object?> get props => [item, message];
}

/// Item updated state
class ItemUpdated extends MenuState {
  final MenuItemModel item;
  final String message;

  const ItemUpdated({
    required this.item,
    required this.message,
  });

  @override
  List<Object?> get props => [item, message];
}

/// Categories loaded state
class CategoriesLoaded extends MenuState {
  final List<MenuCategoryModel> categories;
  final String message;

  const CategoriesLoaded({
    required this.categories,
    this.message = 'Categories loaded successfully',
  });

  @override
  List<Object?> get props => [categories, message];
}

/// Item marked as out of stock state
class ItemMarkedOutOfStock extends MenuState {
  final MenuItemModel item;
  final String message;

  const ItemMarkedOutOfStock({
    required this.item,
    required this.message,
  });

  @override
  List<Object?> get props => [item, message];
}

/// Item deleted state
class ItemDeleted extends MenuState {
  final int deletedItemId;
  final String message;

  const ItemDeleted({
    required this.deletedItemId,
    required this.message,
  });

  @override
  List<Object?> get props => [deletedItemId, message];
}

/// Error state
class MenuError extends MenuState {
  final String message;
  final int? statusCode;

  const MenuError({
    required this.message,
    this.statusCode,
  });

  @override
  List<Object?> get props => [message, statusCode];
}
