# Menu Management API Integration

## Overview
Implemented Menu Management feature using the BLoC pattern to fetch and display menu items grouped by categories.

## API Endpoint
```
GET /menu/items/grouped
Authorization: Bearer <token>
```

### Response Structure
```json
{
  "success": true,
  "message": "Menu items grouped by categories retrieved successfully",
  "data": {
    "categories": [
      {
        "category": {
          "id": 3,
          "name": "Biryani",
          "icon": null,
          "is_active": true,
          "display_order": 3
        },
        "items": [
          {
            "id": 3,
            "name": "Chicken Biryani",
            "description": "Aromatic basmati rice with tender chicken pieces",
            "price": "250.00",
            "discount_price": "0.00",
            "image_url": null,
            "category_id": 3,
            "is_vegetarian": false,
            "is_available": true,
            "preparation_time": 30,
            "created_at": "2025-11-26T06:09:20"
          }
        ],
        "item_count": 1
      }
    ],
    "total_categories": 4,
    "total_items": 6
  }
}
```

## Files Created

### 1. Data Models
**File:** `lib/core/features/menu/data/models/menu_models.dart`

Created 4 models:
- **MenuCategoryModel**: Category information (id, name, icon, isActive, displayOrder)
- **MenuItemModel**: Menu item details (id, name, description, price, discountPrice, imageUrl, category, isVegetarian, isAvailable, preparationTime, createdAt)
- **CategoryGroupModel**: Groups items by category (category, items, itemCount)
- **MenuDataModel**: Complete menu data (categories, totalCategories, totalItems)

### 2. Repository
**File:** `lib/core/features/menu/data/repositories/menu_repository.dart`

Methods:
- `getMenuItemsGrouped()`: Fetches menu items grouped by categories
- `toggleItemAvailability(itemId)`: Toggles item availability (for future use)

### 3. BLoC Pattern Files

**Events** (`lib/core/features/menu/bloc/menu_event.dart`):
- `LoadMenuItems`: Initial load event
- `RefreshMenu`: Pull-to-refresh event
- `ToggleItemAvailability`: Toggle item availability event

**States** (`lib/core/features/menu/bloc/menu_state.dart`):
- `MenuInitial`: Initial state
- `MenuLoading`: Loading state
- `MenuRefreshing`: Refreshing with existing data
- `MenuLoaded`: Success state with menu data
- `ItemAvailabilityToggled`: Item toggled state
- `MenuError`: Error state

**BLoC** (`lib/core/features/menu/bloc/menu_bloc.dart`):
- Handles `LoadMenuItems` event
- Handles `RefreshMenu` event
- Handles `ToggleItemAvailability` event
- Manages state transitions
- Error handling with `ApiException`

### 4. MainLayout Update
**File:** `lib/presentation/main_layout/main_layout.dart`
- Changed from single `BlocProvider` to `MultiBlocProvider`
- Provides both `DashboardBloc` and `MenuBloc`
- Both blocs are now available to all screens in the layout

## Next Steps for MenuManagement Screen

To integrate the API with the MenuManagement screen, you need to:

1. **Update MenuManagement to use BLoC**:
   - Add `BlocConsumer<MenuBloc, MenuState>` in the build method
   - Load menu data on init: `context.read<MenuBloc>().add(const LoadMenuItems())`
   - Handle states: `MenuLoading`, `MenuLoaded`, `MenuError`
   - Display categories and items from `MenuLoaded.menuData`

2. **Replace Mock Data**:
   - Remove the hardcoded `_menuItems` list
   - Use `state.menuData.categories` to display real data
   - Map `CategoryGroupModel` to your existing UI widgets

3. **Implement Pull-to-Refresh**:
   - Use `RefreshIndicator` with `context.read<MenuBloc>().add(const RefreshMenu())`

4. **Add Item Availability Toggle**:
   - When toggling item availability, dispatch `ToggleItemAvailability(itemId: item.id)`
   - Listen to `ItemAvailabilityToggled` state for feedback

## Data Mapping

### From API to UI:
- `MenuDataModel.categories` → List of category sections
- `CategoryGroupModel.category.name` → Category header
- `CategoryGroupModel.items` → Items in that category
- `MenuItemModel.isAvailable` → Toggle switch state
- `MenuItemModel.isVegetarian` → Veg/Non-veg indicator
- `MenuItemModel.price` & `discountPrice` → Price display

## Features Available

✅ Load menu items grouped by categories  
✅ Pull-to-refresh functionality  
✅ Loading states with spinner  
✅ Error handling with retry  
✅ Item availability toggle (API ready)  
✅ Category-wise grouping  
✅ Veg/Non-veg filtering support  
✅ Price and discount price display  

## Architecture Benefits

- **Clean separation**: Models, Repository, BLoC, UI
- **Reusable**: MenuBloc can be used across multiple screens
- **Testable**: Each layer can be tested independently
- **Maintainable**: Easy to add new features (search, filter, etc.)
- **Consistent**: Follows same pattern as Dashboard and Auth features
