# Add Menu Item Implementation

## Summary
Implemented the "Add Menu Item" functionality using the BLoC pattern, connecting the UI to the `POST /menu/item/add` API endpoint.

## Changes Made

### 1. Repository Update
**File:** `lib/core/features/menu/data/repositories/menu_repository.dart`
- Added `addMenuItem(Map<String, dynamic> itemData)` method.
- Uses `ApiClient.post` to send data to `/menu/item/add`.

### 2. BLoC Updates
**File:** `lib/core/features/menu/bloc/menu_event.dart`
- Added `AddMenuItem` event which carries the item data.

**File:** `lib/core/features/menu/bloc/menu_state.dart`
- Added `ItemAdded` state to indicate successful addition.

**File:** `lib/core/features/menu/bloc/menu_bloc.dart`
- Registered `_onAddMenuItem` handler.
- Implemented `_onAddMenuItem` to:
    1. Call repository to add item.
    2. Emit `ItemAdded` state on success.
    3. Reload menu items (`getMenuItemsGrouped`) to reflect changes immediately.
    4. Emit `MenuLoaded` with updated data.

### 3. UI Updates
**File:** `lib/presentation/menu_management/widgets/add_edit_item_sheet.dart`
- Removed `onSave` callback.
- Updated `_saveItem` to:
    - Construct the data map matching API requirements.
    - Dispatch `AddMenuItem` event directly via `context.read<MenuBloc>().add(...)`.
    - Close the sheet.

**File:** `lib/presentation/menu_management/menu_management.dart`
- Removed `onSave` parameter usage when opening `AddEditItemSheet`.
- Added `BlocListener` logic to listen for `ItemAdded` state and show a success SnackBar.

## API Data Format
The `AddMenuItem` event sends data in the following format:
```json
{
  "name": "Item Name",
  "description": "Description",
  "price": 100.0,
  "discount_price": 0,
  "image_url": "",
  "category_id": 1,
  "is_vegetarian": true,
  "is_available": true,
  "preparation_time": 20
}
```

## How to Test
1. Open "Menu Management".
2. Tap the "Add Item" FAB.
3. Fill in the details (Name, Price, Prep Time, Category, etc.).
4. Tap "Add Item".
5. You should see a success message and the new item should appear in the list.
