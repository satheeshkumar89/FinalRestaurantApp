# Restaurant Status Toggle Implementation

## Overview
Implemented restaurant online/offline status toggle functionality using the BLoC pattern, integrated with the Dashboard feature.

## API Endpoint
```
PUT /dashboard/toggle-status
Authorization: Bearer <token>
```

### Response
```json
{
  "success": true,
  "message": "Restaurant is now online",
  "data": {
    "restaurant_id": 3,
    "restaurant_name": "sada",
    "is_open": true,
    "status": "online"
  }
}
```

## Files Modified

### 1. Data Model
**File:** `lib/core/features/dashboard/data/models/dashboard_summary_model.dart`
- Added `RestaurantStatusModel` class with fields:
  - `restaurantId`: Restaurant ID
  - `restaurantName`: Restaurant name
  - `isOpen`: Boolean status (true = online, false = offline)
  - `status`: String status ("online" or "offline")

### 2. Repository
**File:** `lib/core/features/dashboard/data/repositories/dashboard_repository.dart`
- Added `toggleStatus()` method
- Makes PUT request to `/dashboard/toggle-status`
- Returns `ApiResponse<RestaurantStatusModel>`

### 3. BLoC Event
**File:** `lib/core/features/dashboard/bloc/dashboard_event.dart`
- Added `ToggleRestaurantStatus` event
- Triggered when user taps the online/offline toggle

### 4. BLoC State
**File:** `lib/core/features/dashboard/bloc/dashboard_state.dart`
- Added `StatusToggled` state with fields:
  - `isOnline`: Current online/offline status
  - `message`: Success message from API
  - `restaurantName`: Restaurant name

### 5. BLoC
**File:** `lib/core/features/dashboard/bloc/dashboard_bloc.dart`
- Added `_onToggleRestaurantStatus` handler
- Calls repository's `toggleStatus()` method
- Emits `StatusToggled` on success
- Emits `DashboardError` on failure

### 6. UI - DashboardHome
**File:** `lib/presentation/dashboard_home/dashboard_home.dart`
- Changed `_isOnline` initial value to `false`
- Added `_handleToggleStatus()` method to trigger BLoC event
- Updated `StatusToggleWidget` to call `_handleToggleStatus()`
- Added `StatusToggled` listener in `BlocConsumer`:
  - Updates `_isOnline` state
  - Shows success SnackBar with appropriate color
  - Green for online, gray for offline

## Features

1. **Toggle Functionality**: User can tap the toggle switch in the AppBar
2. **API Integration**: Calls backend API to update restaurant status
3. **State Management**: Uses BLoC pattern for clean state management
4. **Visual Feedback**: 
   - Toggle switch updates to reflect current status
   - SnackBar shows success/error messages
   - Green color for online, gray for offline
5. **Error Handling**: Shows error messages if API call fails

## User Flow

1. User taps the online/offline toggle in the AppBar
2. `ToggleRestaurantStatus` event is dispatched
3. BLoC calls the API via repository
4. API toggles the status and returns new state
5. BLoC emits `StatusToggled` state
6. UI updates:
   - Toggle switch reflects new status
   - SnackBar shows confirmation message
   - Color changes based on status

## Status Colors

- **Online**: Green (#38A169)
- **Offline**: Gray (#718096)

## Error Handling

- Network errors are caught and displayed via SnackBar
- API errors show the error message from backend
- Toggle state reverts if API call fails
