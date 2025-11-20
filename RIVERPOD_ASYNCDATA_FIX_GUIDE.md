# Fix Riverpod AsyncData SharedPreferences Type Cast Error

## Problem Description
Error: `'AsyncData<SharedPreferences>' is not a subtype of type 'SharedPreferences' in type cast`

This error occurs when code attempts to directly cast a Riverpod `AsyncData` wrapper to the underlying type without proper unwrapping.

## Root Cause Analysis

When you use `FutureProvider`, Riverpod wraps the result in `AsyncValue<T>` which has three states:
- `AsyncData<T>` - Contains the actual data
- `AsyncLoading` - Loading in progress
- `AsyncError` - Error occurred

**❌ WRONG:**
```dart
// This WILL NOT work!
final prefs = ref.watch(sharedPreferencesProvider) as SharedPreferences;
// Error: AsyncData<SharedPreferences> cannot be cast to SharedPreferences
```

**✅ CORRECT - Pattern 1 (Using .future):**
```dart
final prefs = await ref.watch(sharedPreferencesProvider.future);
```

**✅ CORRECT - Pattern 2 (Using maybeWhen):**
```dart
final prefsAsync = ref.watch(sharedPreferencesProvider);
final prefs = prefsAsync.maybeWhen(
  data: (data) => data,
  orElse: () => null,
);
```

**✅ CORRECT - Pattern 3 (Using when with exhaustive handling):**
```dart
final prefsAsync = ref.watch(sharedPreferencesProvider);
final prefs = prefsAsync.when(
  data: (data) => data,
  loading: () => null,
  error: (error, stack) => null,
);
```

## Files to Check and Fix

### 1. **Repository Providers** (`lib/core/providers/repository_providers.dart`)

**✅ CORRECT USAGE at Line 66:**
```dart
final userRepositoryProvider = FutureProvider<UserRepository>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  final dio = ref.watch(dioProvider);
  return UserRepository(dio, prefs);
});
```

### 2. **Auth Provider** (`lib/features/auth/presentation/providers/auth_provider.dart`)

**✅ CORRECT DEFINITION at Lines 77-81:**
```dart
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});
```

**✅ CORRECT USAGE at Lines 91-94:**
```dart
final repository = authRepositoryAsync.maybeWhen(
  data: (data) => data,
  orElse: () => null,
);
```

## Finding the Issue

If you're still experiencing this error, search for these patterns in your codebase:

### Pattern 1: Direct casting
```dart
// ❌ WRONG
ref.watch(sharedPreferencesProvider) as SharedPreferences
```

### Pattern 2: Missing .future
```dart
// ❌ WRONG
final prefs = ref.watch(sharedPreferencesProvider);
// Direct usage without unwrapping

// ✅ CORRECT
final prefs = await ref.watch(sharedPreferencesProvider.future);
```

### Pattern 3: Forgetting async/await
```dart
// ❌ WRONG in non-async function
final prefs = ref.watch(sharedPreferencesProvider); // Returns AsyncValue!

// ✅ CORRECT in async function
final prefs = await ref.watch(sharedPreferencesProvider.future);
```

## Search Commands

```powershell
# Search for problematic patterns
rg 'watch\(sharedPreferencesProvider\)\s+as' 
rg 'watch\(sharedPreferencesProvider\)(?!\.future)'
rg 'as\s+SharedPreferences'
```

## Solution Steps

1. **Identify the problematic line** - Look for the error stack trace
2. **Check if using .future** - If not, add `.future`
3. **Ensure async context** - Use `await` if in async function
4. **Use pattern matching** - If in UI/widget, use `.maybeWhen()` or `.when()`
5. **Test thoroughly** - Run `flutter pub get && flutter analyze`

## Best Practices

### In FutureProviders (Use .future):
```dart
final myProvider = FutureProvider<MyRepository>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return MyRepository(prefs);
});
```

### In StateNotifierProviders (Use maybeWhen):
```dart
final myStateProvider = StateNotifierProvider<MyNotifier, MyState>((ref) {
  final prefsAsync = ref.watch(sharedPreferencesProvider);
  final prefs = prefsAsync.maybeWhen(
    data: (data) => data,
    orElse: () => null,
  );
  if (prefs == null) {
    throw Exception('SharedPreferences not initialized');
  }
  return MyNotifier(prefs);
});
```

### In Widget Build Methods (Use pattern matching):
```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(sharedPreferencesProvider);
    
    return prefsAsync.when(
      data: (prefs) => Text('Ready'),
      loading: () => CircularProgressIndicator(),
      error: (error, _) => Text('Error: $error'),
    );
  }
}
```

## Testing

After fixing, run:
```bash
flutter pub get
flutter analyze
flutter test
```

## References

- [Riverpod Documentation - FutureProvider](https://riverpod.dev/docs/providers/future_provider)
- [Riverpod AsyncValue Handling](https://riverpod.dev/docs/essentials/first_request#handling-the-async-value)