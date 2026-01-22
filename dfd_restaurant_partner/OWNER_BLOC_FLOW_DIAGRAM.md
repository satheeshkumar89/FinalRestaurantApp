```mermaid
# OTP Verification and OwnerBloc Flow

## Architecture Diagram

┌─────────────────────────────────────────────────────────────────┐
│                         User Interface                          │
│                   (OtpVerificationScreen)                       │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         │ User enters OTP
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                         AuthBloc                                │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ Events:                                                   │  │
│  │  - SendOtpRequested                                      │  │
│  │  - VerifyOtpRequested ◄─── User input                   │  │
│  └──────────────────────────────────────────────────────────┘  │
│                         │                                       │
│                         │ Call API                              │
│                         ▼                                       │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ AuthRepository                                           │  │
│  │  - verifyOtp(phone, otp)                                │  │
│  └──────────────────────────────────────────────────────────┘  │
│                         │                                       │
│                         │ API Response                          │
│                         ▼                                       │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ States:                                                   │  │
│  │  - AuthLoading                                           │  │
│  │  - Authenticated ◄─── Contains VerifyOtpResponseModel    │  │
│  │  - AuthError                                             │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         │ Authenticated state emitted
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│              BlocConsumer Listener                              │
│              (in OtpVerificationScreen)                         │
│                                                                 │
│  if (state is Authenticated) {                                 │
│    context.read<OwnerBloc>().add(                              │
│      SetOwnerData(                                             │
│        owner: state.authData.owner,                            │
│        accessToken: state.authData.accessToken,                │
│      ),                                                         │
│    );                                                           │
│  }                                                              │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         │ SetOwnerData event
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                         OwnerBloc                               │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ Events:                                                   │  │
│  │  - SetOwnerData ◄─── From AuthBloc success              │  │
│  │  - UpdateOwnerProfile                                    │  │
│  │  - LoadOwnerData                                         │  │
│  │  - ClearOwnerData                                        │  │
│  │  - RefreshOwnerData                                      │  │
│  └──────────────────────────────────────────────────────────┘  │
│                         │                                       │
│                         │ Save to SharedPreferences             │
│                         ▼                                       │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ Local Storage                                            │  │
│  │  - owner_data: JSON                                      │  │
│  │  - access_token: String                                  │  │
│  └──────────────────────────────────────────────────────────┘  │
│                         │                                       │
│                         │ Data saved                            │
│                         ▼                                       │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │ States:                                                   │  │
│  │  - OwnerInitial                                          │  │
│  │  - OwnerLoading                                          │  │
│  │  - OwnerLoaded ◄─── Contains owner + token              │  │
│  │  - OwnerProfileUpdated                                   │  │
│  │  - OwnerError                                            │  │
│  │  - OwnerCleared                                          │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         │ OwnerLoaded state emitted
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Any Screen in App                            │
│                                                                 │
│  BlocBuilder<OwnerBloc, OwnerState>(                           │
│    builder: (context, state) {                                 │
│      if (state is OwnerLoaded) {                               │
│        return Text(state.displayName);                         │
│      }                                                          │
│      return Loading();                                         │
│    },                                                           │
│  )                                                              │
└─────────────────────────────────────────────────────────────────┘

## Data Flow

┌──────────────┐
│   API Call   │
│ /verify-otp  │
└──────┬───────┘
       │
       │ Response
       ▼
┌────────────────────────────────────────┐
│ {                                      │
│   "access_token": "eyJhbGci...",      │
│   "token_type": "bearer",             │
│   "owner": {                          │
│     "id": 3,                          │
│     "full_name": "",                  │
│     "email": "",                      │
│     "phone_number": "+4532...",       │
│     "is_active": true,                │
│     "created_at": "2025-11-24..."     │
│   }                                    │
│ }                                      │
└────────┬───────────────────────────────┘
         │
         │ Parsed to
         ▼
┌────────────────────────────────────────┐
│   VerifyOtpResponseModel               │
│   ├── accessToken: String              │
│   ├── tokenType: String                │
│   └── owner: OwnerModel                │
│       ├── id: int                      │
│       ├── fullName: String             │
│       ├── email: String                │
│       ├── phoneNumber: String          │
│       ├── isActive: bool               │
│       └── createdAt: DateTime          │
└────────┬───────────────────────────────┘
         │
         │ Stored in
         ▼
┌────────────────────────────────────────┐
│   OwnerBloc State                      │
│   (OwnerLoaded)                        │
│   ├── owner: OwnerModel                │
│   ├── accessToken: String              │
│   ├── isProfileComplete: bool          │
│   └── displayName: String              │
└────────┬───────────────────────────────┘
         │
         │ Persisted to
         ▼
┌────────────────────────────────────────┐
│   SharedPreferences                    │
│   ├── owner_data: JSON string          │
│   └── access_token: String             │
└────────────────────────────────────────┘

## State Transitions

┌─────────────┐
│   Initial   │
│  OwnerBloc  │
└──────┬──────┘
       │
       │ SetOwnerData event
       ▼
┌─────────────┐
│   Loading   │
│ OwnerLoading│
└──────┬──────┘
       │
       │ Save successful
       ▼
┌─────────────┐
│   Loaded    │
│ OwnerLoaded │ ◄──┐
└──────┬──────┘    │
       │           │
       │ UpdateOwnerProfile event
       ▼           │
┌─────────────┐    │
│   Loading   │    │
│ OwnerLoading│    │
└──────┬──────┘    │
       │           │
       │ Update successful
       ▼           │
┌──────────────┐   │
│   Updated    │   │
│OwnerProfile  │   │
│   Updated    │   │
└──────┬───────┘   │
       │           │
       │ Auto-transition
       └───────────┘

## Usage in Different Screens

┌─────────────────────────────────────────────────────────────┐
│                     App Lifecycle                           │
└─────────────────────────────────────────────────────────────┘

1. Splash Screen
   ├── LoadOwnerData event
   ├── Check OwnerLoaded state
   └── Navigate to Login or Home

2. Login Screen
   ├── Send OTP (AuthBloc)
   └── Navigate to OTP Screen

3. OTP Verification Screen
   ├── Verify OTP (AuthBloc)
   ├── On success: SetOwnerData (OwnerBloc)
   └── Navigate to Home

4. Home Screen
   ├── BlocBuilder<OwnerBloc>
   ├── Display owner.displayName
   └── Check owner.isActive

5. Profile Screen
   ├── BlocBuilder<OwnerBloc>
   ├── Display owner data
   ├── UpdateOwnerProfile event
   └── Show success message

6. Settings Screen
   ├── Logout button
   ├── ClearOwnerData event
   └── Navigate to Login

7. Any Protected Screen
   ├── BlocBuilder<OwnerBloc>
   ├── Check if OwnerLoaded
   └── Redirect if not authenticated

## Helper Methods Flow

┌─────────────────────────────────────────┐
│   OwnerBloc Helper Methods              │
└─────────────────────────────────────────┘

1. currentOwner
   ├── Check if state is OwnerLoaded
   └── Return owner or null

2. accessToken
   ├── Check if state is OwnerLoaded
   └── Return token or null

3. isAuthenticated
   ├── Check if state is OwnerLoaded
   └── Return true or false

Usage:
  final bloc = context.read<OwnerBloc>();
  final owner = bloc.currentOwner;
  final token = bloc.accessToken;
  final isAuth = bloc.isAuthenticated;

## Error Handling Flow

┌─────────────────────────────────────────┐
│   Error Scenarios                       │
└─────────────────────────────────────────┘

1. Save Failed
   SetOwnerData → OwnerLoading → OwnerError
   └── Show error message

2. Load Failed
   LoadOwnerData → OwnerLoading → OwnerError
   └── Show retry button

3. Update Failed
   UpdateOwnerProfile → OwnerLoading → OwnerError
   └── Show error, keep old data

4. No Data Available
   LoadOwnerData → OwnerInitial
   └── Navigate to login

## BLoC Communication

┌──────────┐         ┌──────────┐
│ AuthBloc │────────▶│OwnerBloc│
└──────────┘         └──────────┘
     │                    │
     │ Authenticated      │ OwnerLoaded
     │ state              │ state
     ▼                    ▼
┌──────────────────────────────┐
│    UI Components             │
│  - Show success              │
│  - Navigate                  │
│  - Display owner data        │
└──────────────────────────────┘
```
