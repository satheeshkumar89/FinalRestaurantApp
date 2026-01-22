import 'package:equatable/equatable.dart';

abstract class MenuEvent extends Equatable {
  const MenuEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load menu items
class LoadMenuItems extends MenuEvent {
  const LoadMenuItems();
}

/// Event to refresh menu
class RefreshMenu extends MenuEvent {
  const RefreshMenu();
}

/// Event to load categories
class LoadCategories extends MenuEvent {
  const LoadCategories();
}

/// Event to toggle item availability
class ToggleItemAvailability extends MenuEvent {
  final int itemId;
  final bool isAvailable;

  const ToggleItemAvailability({
    required this.itemId,
    required this.isAvailable,
  });

  @override
  List<Object?> get props => [itemId, isAvailable];
}

/// Event to add a new menu item
class AddMenuItem extends MenuEvent {
  final Map<String, dynamic> itemData;
  final dynamic imageFile; // XFile or File

  const AddMenuItem({
    required this.itemData,
    this.imageFile,
  });

  @override
  List<Object?> get props => [itemData, imageFile];
}

/// Event to update a menu item
class UpdateMenuItem extends MenuEvent {
  final int itemId;
  final Map<String, dynamic> itemData;
  final dynamic imageFile; // XFile or File

  const UpdateMenuItem({
    required this.itemId,
    required this.itemData,
    this.imageFile,
  });

  @override
  List<Object?> get props => [itemId, itemData, imageFile];
}

/// Event to mark item as out of stock
class MarkItemOutOfStock extends MenuEvent {
  final int itemId;

  const MarkItemOutOfStock({required this.itemId});

  @override
  List<Object?> get props => [itemId];
}

/// Event to delete a menu item
class DeleteMenuItem extends MenuEvent {
  final int itemId;

  const DeleteMenuItem({required this.itemId});

  @override
  List<Object?> get props => [itemId];
}
