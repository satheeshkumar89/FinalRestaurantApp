# Order Flow Update Implementation

## Overview
This document outlines the implementation of the updated order flow for the DFD Restaurant Partner app, including the new "Hand Over" functionality.

## Changes Implemented

### 1. Order Status Flow Updates

#### New Orders Query
- **Status Filter**: `PENDING`
- **Endpoint**: `GET /orders/new`
- Orders with status `PENDING` are displayed in the "New Orders" section

#### Ongoing Orders Query
- **Status Filters**: `['ACCEPTED', 'PREPARING', 'READY']`
- **Endpoint**: `GET /orders/ongoing`
- Orders with these statuses are displayed in the "Ongoing Orders" section

### 2. Hand Over Functionality

#### New API Endpoint
- **Endpoint**: `PUT /orders/{id}/handover`
- **Purpose**: Hand over order from restaurant to delivery partner
- **Trigger**: When order status is `READY`

#### Updated Order Flow
The order flow now follows this sequence:
1. **PENDING** → Accept Order → **ACCEPTED**
2. **ACCEPTED** → Mark as Preparing → **PREPARING**
3. **PREPARING** → Ready for Pickup → **READY**
4. **READY** → Hand Over to Delivery Partner → **HANDED_OVER** (or next status)
5. **PICKED_UP** → Mark as Delivered → **DELIVERED**

### 3. Code Changes

#### Repository Layer (`orders_repository.dart`)
- Added `handoverOrder(int orderId)` method
- Calls `PUT /orders/{orderId}/handover` endpoint

#### BLoC Layer (`orders_bloc.dart`, `orders_event.dart`)
- Added `HandoverOrder` event class
- Implemented `_onHandoverOrder` handler
- Refreshes ongoing and completed orders lists after handover

#### UI Layer (`order_details_tracking.dart`)
- Updated `_getNextStatusLabel()` to show "Hand Over to Delivery Partner" for READY status
- Updated `_getNextAction()` to return 'handover' for READY status
- Modified `_updateOrderStatus()` to trigger `HandoverOrder` event for handover action
- Changed status match from 'new' to 'pending' to align with backend

### 4. Status Button Labels

| Current Status | Button Label |
|---------------|--------------|
| PENDING | Accept Order |
| ACCEPTED | Mark as Preparing |
| PREPARING | Ready for Pickup |
| READY | **Hand Over to Delivery Partner** |
| PICKED_UP | Mark as Delivered |

## Testing Checklist

- [ ] New orders (PENDING status) appear in "New Orders" tab
- [ ] Ongoing orders (ACCEPTED, PREPARING, READY statuses) appear in "Ongoing Orders" tab
- [ ] "Hand Over to Delivery Partner" button appears for orders with READY status
- [ ] Clicking "Hand Over" button successfully calls the API
- [ ] Order moves out of ongoing orders list after handover
- [ ] Order status updates correctly after handover
- [ ] Error handling works properly if handover fails

## Benefits

1. **Clear Separation**: New orders (PENDING) are now clearly separated from ongoing orders
2. **Better Workflow**: Restaurant staff can easily track orders that need to be handed over
3. **Accurate Status**: READY status specifically indicates orders waiting for delivery partner pickup
4. **Improved UX**: Specific "Hand Over" action makes it clear what the restaurant needs to do

## Notes

- The backend must support the `/orders/{id}/handover` endpoint
- Backend should handle the status transition from READY to the appropriate next status (likely PICKED_UP or OUT_FOR_DELIVERY)
- Socket.IO notifications should be triggered on handover to notify delivery partners
