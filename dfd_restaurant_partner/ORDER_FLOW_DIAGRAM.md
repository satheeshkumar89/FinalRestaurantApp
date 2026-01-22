# Restaurant Partner Order Flow Diagram

## Order Status Transition Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                     RESTAURANT PARTNER APP                       │
└─────────────────────────────────────────────────────────────────┘

┌─────────────────┐
│   NEW ORDERS    │  ← Filter: status == 'PENDING'
│   (Pending)     │    Endpoint: GET /orders/new
└────────┬────────┘
         │
         │ [Accept Order]
         │ PUT /orders/{id}/accept
         ▼
┌─────────────────┐
│ ONGOING ORDERS  │  ← Filter: status IN ['ACCEPTED', 'PREPARING', 'READY']
│                 │    Endpoint: GET /orders/ongoing
│  ┌───────────┐  │
│  │ ACCEPTED  │  │
│  └─────┬─────┘  │
│        │        │
│        │ [Mark as Preparing]
│        │ PUT /orders/{id}/preparing
│        ▼        │
│  ┌───────────┐  │
│  │ PREPARING │  │
│  └─────┬─────┘  │
│        │        │
│        │ [Ready for Pickup]
│        │ PUT /orders/{id}/ready
│        ▼        │
│  ┌───────────┐  │
│  │   READY   │  │  ⭐ NEW STEP
│  └─────┬─────┘  │
│        │        │
│        │ [Hand Over to Delivery Partner]  ⭐ NEW BUTTON
│        │ PUT /orders/{id}/handover        ⭐ NEW ENDPOINT
│        ▼        │
└────────┼────────┘
         │
         ▼
┌─────────────────┐
│  HANDED OVER /  │
│   PICKED UP     │  ← Order transfers to delivery partner
└────────┬────────┘
         │
         │ [Delivery Partner Action]
         ▼
┌─────────────────┐
│ COMPLETED       │  ← Filter: status == 'DELIVERED'
│   (Delivered)   │    Endpoint: GET /orders/completed
└─────────────────┘
```

## Order Tabs Organization

### Tab 1: New Orders
```
┌──────────────────────────────────┐
│         NEW ORDERS TAB           │
├──────────────────────────────────┤
│                                  │
│  📋 Order #1001  [PENDING]       │
│  ├─ Customer: John Doe           │
│  ├─ Items: 3                     │
│  └─ [Accept Order] [Reject]      │
│                                  │
│  📋 Order #1002  [PENDING]       │
│  ├─ Customer: Jane Smith         │
│  ├─ Items: 2                     │
│  └─ [Accept Order] [Reject]      │
│                                  │
└──────────────────────────────────┘
```

### Tab 2: Ongoing Orders
```
┌──────────────────────────────────┐
│       ONGOING ORDERS TAB         │
├──────────────────────────────────┤
│                                  │
│  🔵 Order #999  [ACCEPTED]       │
│  ├─ Customer: Bob Wilson         │
│  ├─ Items: 4                     │
│  └─ [Mark as Preparing]          │
│                                  │
│  🟡 Order #998  [PREPARING]      │
│  ├─ Customer: Alice Brown        │
│  ├─ Items: 1                     │
│  └─ [Ready for Pickup]           │
│                                  │
│  🟢 Order #997  [READY]          │  ⭐ NEW STATUS
│  ├─ Customer: Charlie Davis      │
│  ├─ Items: 5                     │
│  └─ [Hand Over] [Call]           │  ⭐ NEW BUTTON
│                                  │
└──────────────────────────────────┘
```

### Tab 3: Completed Orders
```
┌──────────────────────────────────┐
│     COMPLETED ORDERS TAB         │
├──────────────────────────────────┤
│                                  │
│  ✅ Order #996  [DELIVERED]      │
│  ├─ Customer: Emma Taylor        │
│  ├─ Delivered: 2h ago            │
│  └─ [View Details]               │
│                                  │
│  ✅ Order #995  [DELIVERED]      │
│  ├─ Customer: Frank Miller       │
│  ├─ Delivered: 3h ago            │
│  └─ [View Details]               │
│                                  │
└──────────────────────────────────┘
```

## API Call Sequence

### Handover Action Flow
```
1. Restaurant marks order as READY
   └─► PUT /orders/{id}/ready
       └─► Status: READY
       
2. Order appears in Ongoing Orders with READY status
   └─► GET /orders/ongoing returns order
   
3. Restaurant clicks "Hand Over to Delivery Partner"
   └─► PUT /orders/{id}/handover
       └─► Backend Updates:
           ├─► Order status changes
           ├─► Delivery partner assigned (if not already)
           ├─► Socket.IO notification sent
           └─► Response with updated order
           
4. App refreshes order lists
   ├─► LoadOngoingOrders event
   └─► LoadCompletedOrders event
   
5. Order moves to appropriate list based on new status
```

## Status Color Coding

| Status    | Color  | Icon | Description |
|-----------|--------|------|-------------|
| PENDING   | Gray   | 📋   | Waiting for restaurant acceptance |
| ACCEPTED  | Blue   | 🔵   | Restaurant accepted, preparing to start |
| PREPARING | Yellow | 🟡   | Food is being prepared |
| READY     | Green  | 🟢   | Food ready, waiting for delivery partner |
| HANDED_OVER| Purple| 🟣   | Given to delivery partner |
| DELIVERED | Green  | ✅   | Successfully delivered to customer |

## Key Changes Summary

1. **New Orders Tab** now shows only `PENDING` status orders
2. **Ongoing Orders Tab** now includes `READY` status orders
3. **New Button**: "Hand Over to Delivery Partner" for `READY` orders
4. **New API Endpoint**: `PUT /orders/{id}/handover`
5. **Status Flow**: Added explicit handover step between READY and delivery
