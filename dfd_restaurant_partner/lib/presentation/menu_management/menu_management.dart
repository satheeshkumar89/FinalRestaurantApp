import 'package:dfd_restaurant_partner/core/features/menu/bloc/menu_bloc.dart';
import 'package:dfd_restaurant_partner/core/features/menu/bloc/menu_event.dart';
import 'package:dfd_restaurant_partner/core/features/menu/bloc/menu_state.dart';
import 'package:dfd_restaurant_partner/widgets/custom_app_bar.dart';
import 'package:dfd_restaurant_partner/widgets/custom_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

import 'widgets/add_edit_item_sheet.dart';
import 'widgets/menu_category_section.dart';

class MenuManagement extends StatefulWidget {
  const MenuManagement({super.key});

  @override
  State<MenuManagement> createState() => _MenuManagementState();
}

class _MenuManagementState extends State<MenuManagement> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isMultiSelectMode = false;
  final Set<int> _selectedItems = {};
  final Map<String, bool> _expandedCategories = {};

  @override
  void initState() {
    super.initState();
    // Load menu items from API
    context.read<MenuBloc>().add(const LoadMenuItems());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleCategoryExpansion(String category) {
    setState(() {
      _expandedCategories[category] = !(_expandedCategories[category] ?? false);
    });
  }

  void _editItem(Map<String, dynamic> item) {
    final menuBloc = context.read<MenuBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocProvider.value(
        value: menuBloc,
        child: AddEditItemSheet(
          item: item,
        ),
      ),
    );
  }

  void _deleteItem(Map<String, dynamic> item) {
    final itemId = item['id'] as int;
    context.read<MenuBloc>().add(DeleteMenuItem(itemId: itemId));
  }

  void _markOutOfStock(Map<String, dynamic> item) {
    final itemId = item['id'] as int;
    context.read<MenuBloc>().add(MarkItemOutOfStock(itemId: itemId));
  }

  void _addNewItem() {
    final menuBloc = context.read<MenuBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocProvider.value(
        value: menuBloc,
        child: const AddEditItemSheet(),
      ),
    );
  }

  void _showFilterOptions() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter Options',
                style: theme.textTheme.titleLarge,
              ),
              SizedBox(height: 2.h),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'check_circle',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                title:
                    Text('Available Items', style: theme.textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _searchQuery = ''; // Reset search or apply filter
                  });
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'block',
                  color: theme.colorScheme.error,
                  size: 24,
                ),
                title: Text('Out of Stock', style: theme.textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'eco',
                  color: Colors.green,
                  size: 24,
                ),
                title: Text('Veg Only', style: theme.textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'restaurant',
                  color: Colors.red,
                  size: 24,
                ),
                title: Text('Non-Veg Only', style: theme.textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56.0),
        child: CustomAppBarWithSearch(
          automaticallyImplyLeading: false,
          title: 'Menu Management',
          searchHint: 'Search menu items...',
          onSearchChanged: (query) {
            setState(() {
              _searchQuery = query;
            });
          },
          actions: [
            IconButton(
              icon: CustomIconWidget(
                iconName: 'filter_list',
                color: theme.colorScheme.onSurface,
                size: 24,
              ),
              onPressed: _showFilterOptions,
              tooltip: 'Filter',
            ),
          ],
        ),
      ),
      body: BlocConsumer<MenuBloc, MenuState>(
        listener: (context, state) {
          if (state is MenuError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFE53E3E),
              ),
            );
          }

          if (state is ItemAvailabilityToggled) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF38A169),
              ),
            );
          }

          if (state is ItemAdded) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF38A169),
              ),
            );
          }

          if (state is ItemUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFF38A169),
              ),
            );
          }

          if (state is ItemMarkedOutOfStock) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFE53E3E),
              ),
            );
          }

          if (state is ItemDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFE53E3E),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is MenuLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is MenuError && state is! MenuRefreshing) {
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
                    'Failed to load menu',
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    state.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 3.h),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<MenuBloc>().add(const LoadMenuItems());
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final menuData = state is MenuLoaded
              ? state.menuData
              : state is MenuRefreshing
                  ? state.currentData
                  : null;

          if (menuData == null || menuData.categories.isEmpty) {
            return _buildEmptyState(theme);
          }

          // Initialize expanded categories if not already done
          for (var categoryGroup in menuData.categories) {
            final categoryName =
                categoryGroup.category?.name ?? 'Uncategorized';
            _expandedCategories.putIfAbsent(categoryName, () => true);
          }

          // Filter categories based on search query
          final filteredCategories = menuData.categories.where((categoryGroup) {
            if (_searchQuery.isEmpty) return true;
            return categoryGroup.items.any((item) =>
                item.name.toLowerCase().contains(_searchQuery.toLowerCase()));
          }).toList();

          return RefreshIndicator(
            onRefresh: () async {
              context.read<MenuBloc>().add(const RefreshMenu());
            },
            child: ListView.builder(
              padding: EdgeInsets.only(bottom: 10.h),
              itemCount: filteredCategories.length,
              itemBuilder: (context, index) {
                final categoryGroup = filteredCategories[index];
                final categoryName =
                    categoryGroup.category?.name ?? 'Uncategorized';

                // Filter items by search query
                final items = _searchQuery.isEmpty
                    ? categoryGroup.items
                    : categoryGroup.items
                        .where((item) => item.name
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase()))
                        .toList();

                if (items.isEmpty) return const SizedBox.shrink();

                final isAvailable = items.any((item) => item.isAvailable);

                // Convert MenuItemModel to Map for compatibility with existing widget
                final itemMaps = items
                    .map((item) => {
                          'id': item.id,
                          'name': item.name,
                          'description': item.description ?? '',
                          'price': double.tryParse(item.price) ?? 0.0,
                          'prepTime': item.preparationTime,
                          'category': categoryName,
                          'category_id': item.categoryId,
                          'isVeg': item.isVegetarian,
                          'isAvailable': item.isAvailable,
                          'image': item.imageUrl ?? '',
                          'semanticLabel': item.name,
                        })
                    .toList();

                return MenuCategorySection(
                  categoryName: categoryName,
                  itemCount: items.length,
                  isAvailable: isAvailable,
                  items: itemMaps,
                  onAvailabilityToggle: (value) {
                    // TODO: Implement category availability toggle
                  },
                  onItemEdit: _editItem,
                  onItemDelete: _deleteItem,
                  onItemOutOfStock: _markOutOfStock,
                  onItemAvailabilityToggle: (item, isAvailable) {
                    final itemId = item['id'] as int;
                    context.read<MenuBloc>().add(ToggleItemAvailability(
                          itemId: itemId,
                          isAvailable: isAvailable,
                        ));
                  },
                  isExpanded: _expandedCategories[categoryName] ?? false,
                  onToggleExpand: () => _toggleCategoryExpansion(categoryName),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'menu_add_item_fab',
        onPressed: _addNewItem,
        icon: CustomIconWidget(
          iconName: 'add',
          color: theme.colorScheme.onPrimary,
          size: 24,
        ),
        label: Text(
          'Add Item',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'restaurant_menu',
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              size: 80,
            ),
            SizedBox(height: 3.h),
            Text(
              'No Menu Items Yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Start building your menu by adding your first item',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }
}
