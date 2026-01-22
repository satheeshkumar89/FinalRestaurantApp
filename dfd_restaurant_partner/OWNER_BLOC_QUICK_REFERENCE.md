# OwnerBloc Quick Reference Guide

## Import Statement

```dart
import 'package:dfd_restaurant_partner/core/features/owner/owner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
```

## Common Code Snippets

### 1. Display Owner Name

```dart
BlocBuilder<OwnerBloc, OwnerState>(
  builder: (context, state) {
    if (state is OwnerLoaded) {
      return Text('Welcome, ${state.displayName}');
    }
    return Text('Guest');
  },
)
```

### 2. Show Owner Profile Card

```dart
BlocBuilder<OwnerBloc, OwnerState>(
  builder: (context, state) {
    if (state is OwnerLoaded) {
      final owner = state.owner;
      return Card(
        child: ListTile(
          leading: CircleAvatar(
            child: Text(owner.fullName.isNotEmpty 
              ? owner.fullName[0] 
              : owner.phoneNumber[0]),
          ),
          title: Text(state.displayName),
          subtitle: Text(owner.phoneNumber),
          trailing: Icon(
            owner.isActive ? Icons.check_circle : Icons.cancel,
            color: owner.isActive ? Colors.green : Colors.red,
          ),
        ),
      );
    }
    return CircularProgressIndicator();
  },
)
```

### 3. Update Profile Form

```dart
class ProfileEditForm extends StatefulWidget {
  @override
  _ProfileEditFormState createState() => _ProfileEditFormState();
}

class _ProfileEditFormState extends State<ProfileEditForm> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final ownerBloc = context.read<OwnerBloc>();
    if (ownerBloc.currentOwner != null) {
      _nameController.text = ownerBloc.currentOwner!.fullName;
      _emailController.text = ownerBloc.currentOwner!.email;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OwnerBloc, OwnerState>(
      listener: (context, state) {
        if (state is OwnerProfileUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        } else if (state is OwnerError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is OwnerLoading;
        
        return Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Full Name'),
              enabled: !isLoading,
            ),
            SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
              enabled: !isLoading,
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: isLoading ? null : () {
                context.read<OwnerBloc>().add(
                  UpdateOwnerProfile(
                    fullName: _nameController.text,
                    email: _emailController.text,
                  ),
                );
              },
              child: isLoading 
                ? CircularProgressIndicator()
                : Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
```

### 4. Logout Button

```dart
ElevatedButton(
  onPressed: () {
    // Clear owner data
    context.read<OwnerBloc>().add(const ClearOwnerData());
    
    // Navigate to login
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  },
  child: Text('Logout'),
)
```

### 5. Protected Route Wrapper

```dart
class ProtectedRoute extends StatelessWidget {
  final Widget child;

  const ProtectedRoute({required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OwnerBloc, OwnerState>(
      builder: (context, state) {
        if (state is OwnerLoaded) {
          return child;
        }
        
        // Not authenticated, redirect to login
        Future.microtask(() {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login',
            (route) => false,
          );
        });
        
        return Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

// Usage in routes
'/dashboard': (context) => ProtectedRoute(
  child: DashboardScreen(),
),
```

### 6. Splash Screen with Auto-Login

```dart
class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Try to load saved owner data
    context.read<OwnerBloc>().add(const LoadOwnerData());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OwnerBloc, OwnerState>(
      listener: (context, state) {
        if (state is OwnerLoaded) {
          // User is logged in, go to home
          Navigator.pushReplacementNamed(context, '/home');
        } else if (state is OwnerInitial || state is OwnerCleared) {
          // No user data, go to login
          Navigator.pushReplacementNamed(context, '/login');
        } else if (state is OwnerError) {
          // Error loading data, go to login
          Navigator.pushReplacementNamed(context, '/login');
        }
      },
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FlutterLogo(size: 100),
              SizedBox(height: 24),
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading...'),
            ],
          ),
        ),
      ),
    );
  }
}
```

### 7. Profile Completion Check

```dart
BlocBuilder<OwnerBloc, OwnerState>(
  builder: (context, state) {
    if (state is OwnerLoaded) {
      if (!state.isProfileComplete) {
        return CompleteProfileBanner();
      }
      return DashboardContent();
    }
    return LoadingScreen();
  },
)

// Banner widget
class CompleteProfileBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      color: Colors.orange.shade100,
      child: Row(
        children: [
          Icon(Icons.warning, color: Colors.orange),
          SizedBox(width: 12),
          Expanded(
            child: Text('Complete your profile to access all features'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pushNamed(context, '/profile-edit');
            },
            child: Text('Complete Now'),
          ),
        ],
      ),
    );
  }
}
```

### 8. Access Token for API Calls

```dart
Future<void> makeAuthenticatedApiCall() async {
  final ownerBloc = context.read<OwnerBloc>();
  final token = ownerBloc.accessToken;
  
  if (token == null) {
    // Not authenticated
    Navigator.pushNamed(context, '/login');
    return;
  }
  
  // Make API call with token
  final response = await http.get(
    Uri.parse('https://api.example.com/data'),
    headers: {
      'Authorization': 'Bearer $token',
    },
  );
  
  // Handle response
}
```

### 9. Conditional UI Based on Owner Status

```dart
BlocBuilder<OwnerBloc, OwnerState>(
  builder: (context, state) {
    if (state is OwnerLoaded) {
      if (state.owner.isActive) {
        return ActiveUserFeatures();
      } else {
        return InactiveUserMessage();
      }
    }
    return LoginPrompt();
  },
)
```

### 10. AppBar with Owner Info

```dart
AppBar(
  title: Text('Dashboard'),
  actions: [
    BlocBuilder<OwnerBloc, OwnerState>(
      builder: (context, state) {
        if (state is OwnerLoaded) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  child: Text(
                    state.displayName[0].toUpperCase(),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  state.displayName,
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
          );
        }
        return SizedBox();
      },
    ),
  ],
)
```

## Event Cheat Sheet

| Event | When to Use | Parameters |
|-------|-------------|------------|
| `SetOwnerData` | After successful OTP verification | `owner`, `accessToken` |
| `UpdateOwnerProfile` | When user updates their profile | `fullName`, `email` |
| `LoadOwnerData` | On app start, to check if logged in | None |
| `ClearOwnerData` | On logout | None |
| `RefreshOwnerData` | To refresh owner data from API | None |

## State Cheat Sheet

| State | Meaning | What to Show |
|-------|---------|--------------|
| `OwnerInitial` | No data loaded yet | Loading or Login screen |
| `OwnerLoading` | Loading in progress | Loading indicator |
| `OwnerLoaded` | Owner data available | Main app content |
| `OwnerProfileUpdated` | Profile just updated | Success message |
| `OwnerError` | Error occurred | Error message + retry |
| `OwnerCleared` | Logged out | Login screen |

## Helper Properties

```dart
final ownerBloc = context.read<OwnerBloc>();

// Get current owner (null if not loaded)
final owner = ownerBloc.currentOwner;

// Get access token (null if not loaded)
final token = ownerBloc.accessToken;

// Check if authenticated
final isAuth = ownerBloc.isAuthenticated;
```

## Common Patterns

### Pattern 1: Show Different UI for Guest vs Logged In

```dart
BlocBuilder<OwnerBloc, OwnerState>(
  builder: (context, state) {
    if (state is OwnerLoaded) {
      return LoggedInView(owner: state.owner);
    }
    return GuestView();
  },
)
```

### Pattern 2: Navigate Based on State

```dart
BlocListener<OwnerBloc, OwnerState>(
  listener: (context, state) {
    if (state is OwnerLoaded) {
      Navigator.pushReplacementNamed(context, '/home');
    } else if (state is OwnerCleared) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  },
  child: YourWidget(),
)
```

### Pattern 3: Show Loading Overlay

```dart
BlocConsumer<OwnerBloc, OwnerState>(
  listener: (context, state) {
    if (state is OwnerProfileUpdated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile updated!')),
      );
    }
  },
  builder: (context, state) {
    return Stack(
      children: [
        YourContent(),
        if (state is OwnerLoading)
          Container(
            color: Colors.black54,
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  },
)
```

## Testing

```dart
import 'package:bloc_test/bloc_test.dart';

void main() {
  group('OwnerBloc', () {
    late OwnerBloc ownerBloc;

    setUp(() {
      ownerBloc = OwnerBloc();
    });

    tearDown(() {
      ownerBloc.close();
    });

    test('initial state is OwnerInitial', () {
      expect(ownerBloc.state, equals(OwnerInitial()));
    });

    blocTest<OwnerBloc, OwnerState>(
      'emits [OwnerLoading, OwnerLoaded] when SetOwnerData is added',
      build: () => ownerBloc,
      act: (bloc) => bloc.add(
        SetOwnerData(
          owner: mockOwner,
          accessToken: 'mock_token',
        ),
      ),
      expect: () => [
        OwnerLoading(),
        OwnerLoaded(owner: mockOwner, accessToken: 'mock_token'),
      ],
    );
  });
}
```

## Troubleshooting

### Issue: Owner data not persisting
**Solution**: Make sure SharedPreferences is initialized and you're calling `SetOwnerData` after authentication.

### Issue: State not updating UI
**Solution**: Wrap your widget with `BlocBuilder` or `BlocConsumer`.

### Issue: Can't access OwnerBloc
**Solution**: Make sure OwnerBloc is provided in `main.dart` via `MultiBlocProvider`.

### Issue: Navigation not working
**Solution**: Use `BlocListener` for navigation, not `BlocBuilder`.

## Best Practices

1. ✅ Always check state type before accessing data
2. ✅ Use `BlocBuilder` for UI updates
3. ✅ Use `BlocListener` for side effects (navigation, snackbars)
4. ✅ Use `BlocConsumer` when you need both
5. ✅ Clear owner data on logout
6. ✅ Load owner data on app start
7. ✅ Handle all state types in your builders
8. ✅ Show loading indicators during `OwnerLoading`
9. ✅ Handle errors gracefully
10. ✅ Use helper properties (`currentOwner`, `accessToken`, `isAuthenticated`)
