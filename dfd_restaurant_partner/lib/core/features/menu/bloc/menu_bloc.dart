import 'package:dfd_restaurant_partner/core/network/api_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/menu_repository.dart';
import 'menu_event.dart';
import 'menu_state.dart';

class MenuBloc extends Bloc<MenuEvent, MenuState> {
  final MenuRepository _menuRepository;

  MenuBloc({
    required MenuRepository menuRepository,
  })  : _menuRepository = menuRepository,
        super(const MenuInitial()) {
    // Handle load menu items event
    on<LoadMenuItems>(_onLoadMenuItems);

    // Handle refresh menu event
    on<RefreshMenu>(_onRefreshMenu);

    // Handle load categories event
    on<LoadCategories>(_onLoadCategories);

    // Handle toggle item availability event
    on<ToggleItemAvailability>(_onToggleItemAvailability);

    // Handle add menu item event
    on<AddMenuItem>(_onAddMenuItem);

    // Handle update menu item event
    on<UpdateMenuItem>(_onUpdateMenuItem);

    // Handle mark item out of stock event
    on<MarkItemOutOfStock>(_onMarkItemOutOfStock);

    // Handle delete menu item event
    on<DeleteMenuItem>(_onDeleteMenuItem);
  }

  // Load menu items handler
  Future<void> _onLoadMenuItems(
    LoadMenuItems event,
    Emitter<MenuState> emit,
  ) async {
    emit(const MenuLoading());

    try {
      final response = await _menuRepository.getMenuItemsGrouped();

      if (response.success && response.data != null) {
        emit(MenuLoaded(
          menuData: response.data!,
          message: response.message,
        ));
      } else {
        emit(MenuError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(MenuError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(MenuError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Refresh menu handler
  Future<void> _onRefreshMenu(
    RefreshMenu event,
    Emitter<MenuState> emit,
  ) async {
    // If we have current data, show refreshing state
    if (state is MenuLoaded) {
      emit(MenuRefreshing(
        currentData: (state as MenuLoaded).menuData,
      ));
    } else {
      emit(const MenuLoading());
    }

    try {
      final response = await _menuRepository.getMenuItemsGrouped();

      if (response.success && response.data != null) {
        emit(MenuLoaded(
          menuData: response.data!,
          message: response.message,
        ));
      } else {
        emit(MenuError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(MenuError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(MenuError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Load categories handler
  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<MenuState> emit,
  ) async {
    try {
      final response = await _menuRepository.getCategories();

      if (response.success && response.data != null) {
        if (state is MenuLoaded) {
          emit((state as MenuLoaded).copyWith(
            categories: response.data!,
            message: response.message,
          ));
        } else {
          emit(CategoriesLoaded(
            categories: response.data!,
            message: response.message,
          ));
        }
      } else {
        emit(MenuError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(MenuError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(MenuError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Toggle item availability handler
  Future<void> _onToggleItemAvailability(
    ToggleItemAvailability event,
    Emitter<MenuState> emit,
  ) async {
    try {
      final response = await _menuRepository.toggleItemAvailability(
        event.itemId,
        event.isAvailable,
      );

      if (response.success && response.data != null) {
        // Emit item toggled for UI feedback
        emit(ItemAvailabilityToggled(
          item: response.data!,
          message: response.message,
        ));

        // Reload menu to keep data visible
        final menuResponse = await _menuRepository.getMenuItemsGrouped();
        if (menuResponse.success && menuResponse.data != null) {
          emit(MenuLoaded(
            menuData: menuResponse.data!,
            message: menuResponse.message,
          ));
        }
      } else {
        emit(MenuError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(MenuError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(MenuError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Add menu item handler
  Future<void> _onAddMenuItem(
    AddMenuItem event,
    Emitter<MenuState> emit,
  ) async {
    try {
      var itemData = Map<String, dynamic>.from(event.itemData);

      // Handle image upload if file is present
      if (event.imageFile != null) {
        final file = event.imageFile;
        final String fileName = file.name;
        // Simple content type detection based on extension
        String contentType = 'image/jpeg';
        if (fileName.toLowerCase().endsWith('.png')) {
          contentType = 'image/png';
        } else if (fileName.toLowerCase().endsWith('.jpg') ||
            fileName.toLowerCase().endsWith('.jpeg')) {
          contentType = 'image/jpeg';
        }

        // 1. Get presigned URL
        final presignedResponse = await _menuRepository.getPresignedUrl(
          filename: fileName,
          contentType: contentType,
        );

        if (presignedResponse.success && presignedResponse.data != null) {
          final uploadUrl = presignedResponse.data!['upload_url'];
          final publicUrl = presignedResponse.data!['public_url'];

          // 2. Upload to S3
          await _menuRepository.uploadImageToS3(uploadUrl, file, contentType);

          // 3. Update item data with public URL
          itemData['image_url'] = publicUrl;
        } else {
          throw Exception(
              'Failed to get upload URL: ${presignedResponse.message}');
        }
      }

      final response = await _menuRepository.addMenuItem(itemData);

      if (response.success && response.data != null) {
        // Emit item added for UI feedback
        emit(ItemAdded(
          item: response.data!,
          message: response.message,
        ));

        // Reload menu to show the new item
        final menuResponse = await _menuRepository.getMenuItemsGrouped();
        if (menuResponse.success && menuResponse.data != null) {
          emit(MenuLoaded(
            menuData: menuResponse.data!,
            message: menuResponse.message,
          ));
        }
      } else {
        emit(MenuError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(MenuError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(MenuError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Update menu item handler
  Future<void> _onUpdateMenuItem(
    UpdateMenuItem event,
    Emitter<MenuState> emit,
  ) async {
    try {
      var itemData = Map<String, dynamic>.from(event.itemData);

      // Handle image upload if file is present
      if (event.imageFile != null) {
        final file = event.imageFile;
        final String fileName = file.name;
        // Simple content type detection based on extension
        String contentType = 'image/jpeg';
        if (fileName.toLowerCase().endsWith('.png')) {
          contentType = 'image/png';
        } else if (fileName.toLowerCase().endsWith('.jpg') ||
            fileName.toLowerCase().endsWith('.jpeg')) {
          contentType = 'image/jpeg';
        }

        // 1. Get presigned URL
        final presignedResponse = await _menuRepository.getPresignedUrl(
          filename: fileName,
          contentType: contentType,
        );

        if (presignedResponse.success && presignedResponse.data != null) {
          final uploadUrl = presignedResponse.data!['upload_url'];
          final publicUrl = presignedResponse.data!['public_url'];

          // 2. Upload to S3
          await _menuRepository.uploadImageToS3(uploadUrl, file, contentType);

          // 3. Update item data with public URL
          itemData['image_url'] = publicUrl;
        } else {
          throw Exception(
              'Failed to get upload URL: ${presignedResponse.message}');
        }
      }

      final response = await _menuRepository.updateMenuItem(
        event.itemId,
        itemData,
      );

      if (response.success && response.data != null) {
        // Emit item updated for UI feedback
        emit(ItemUpdated(
          item: response.data!,
          message: response.message,
        ));

        // Reload menu to show the updated item
        final menuResponse = await _menuRepository.getMenuItemsGrouped();
        if (menuResponse.success && menuResponse.data != null) {
          emit(MenuLoaded(
            menuData: menuResponse.data!,
            message: response.message,
          ));
        }
      } else {
        emit(MenuError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(MenuError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(MenuError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Mark item out of stock handler
  Future<void> _onMarkItemOutOfStock(
    MarkItemOutOfStock event,
    Emitter<MenuState> emit,
  ) async {
    try {
      final response = await _menuRepository.markItemOutOfStock(event.itemId);

      if (response.success && response.data != null) {
        // Emit item marked out of stock for UI feedback
        emit(ItemMarkedOutOfStock(
          item: response.data!,
          message: response.message,
        ));

        // Reload menu to show the updated item
        final menuResponse = await _menuRepository.getMenuItemsGrouped();
        if (menuResponse.success && menuResponse.data != null) {
          emit(MenuLoaded(
            menuData: menuResponse.data!,
            message: response.message,
          ));
        }
      } else {
        emit(MenuError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(MenuError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(MenuError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }

  // Delete menu item handler
  Future<void> _onDeleteMenuItem(
    DeleteMenuItem event,
    Emitter<MenuState> emit,
  ) async {
    try {
      final response = await _menuRepository.deleteMenuItem(event.itemId);

      if (response.success && response.data != null) {
        final deletedItemId = response.data!['deleted_item_id'] as int;

        // Emit item deleted for UI feedback
        emit(ItemDeleted(
          deletedItemId: deletedItemId,
          message: response.message,
        ));

        // Reload menu to remove the deleted item
        final menuResponse = await _menuRepository.getMenuItemsGrouped();
        if (menuResponse.success && menuResponse.data != null) {
          emit(MenuLoaded(
            menuData: menuResponse.data!,
            message: response.message,
          ));
        }
      } else {
        emit(MenuError(message: response.message));
      }
    } on ApiException catch (e) {
      emit(MenuError(
        message: e.message,
        statusCode: e.statusCode,
      ));
    } catch (e) {
      emit(MenuError(
        message: 'An unexpected error occurred: ${e.toString()}',
      ));
    }
  }
}
