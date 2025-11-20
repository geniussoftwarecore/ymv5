# Diagnostic & Fix Report: AsyncData SharedPreferences Type Cast Error

## Error Analysis
**Error Message:** `'AsyncData<SharedPreferences>' is not a subtype of type 'SharedPreferences' in type cast`

This error indicates that somewhere in your code, you're trying to treat an `AsyncData<SharedPreferences>` (which is a Riverpod wrapper) as if it were a plain `SharedPreferences` object.

## Current Architecture Review ✅

After auditing your codebase, the main provider files are correctly implemented:

### 1. ✅ `repository_providers.dart` - Line 66
```dart
final userRepositoryProvider = FutureProvider<UserRepository>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);  // ✅ CORRECT
  final dio = ref.watch(dioProvider);
  return UserRepository(dio, prefs);
});
```

### 2. ✅ `auth_provider.dart` - Lines 91-94
```dart
final repository = authRepositoryAsync.maybeWhen(
  data: (data) => data,  // ✅ CORRECT
  orElse: () => null,
);
```

## Finding the Issue

Since the main files are correct, the error could be coming from:

### **Scenario 1: In a Widget or Page**
Check any ConsumerWidget that watches `sharedPreferencesProvider`:

```dart
// ❌ WRONG
class MyPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(sharedPreferencesProvider) as SharedPreferences; // ERROR!
  }
}
```

**Fix:**
```dart
// ✅ CORRECT
class MyPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(sharedPreferencesProvider);
    
    return prefsAsync.when(
      data: (prefs) => Text('Ready with prefs'),
      loading: () => CircularProgressIndicator(),
      error: (err, _) => Text('Error: $err'),
    );
  }
}
```

### **Scenario 2: In a StateNotifier**
If initializing StateNotifier incorrectly:

```dart
// ❌ WRONG - FutureProvider returning non-async code
final myNotifierProvider = FutureProvider((ref) {
  final prefs = ref.watch(sharedPreferencesProvider) as SharedPreferences; // ERROR!
  return MyNotifier(prefs);
});
```

**Fix:**
```dart
// ✅ CORRECT - Use StateNotifierProvider instead
final myNotifierProvider = StateNotifierProvider((ref) {
  final prefsAsync = ref.watch(sharedPreferencesProvider);
  final prefs = prefsAsync.maybeWhen(
    data: (data) => data,
    orElse: () => null,
  );
  if (prefs == null) throw Exception('Prefs not initialized');
  return MyNotifier(prefs);
});
```

### **Scenario 3: In a Repository Provider**
```dart
// ❌ WRONG
final myRepoProvider = FutureProvider<MyRepository>((ref) async {
  final prefs = ref.watch(sharedPreferencesProvider); // This returns AsyncValue!
  return MyRepository(prefs); // Type mismatch!
});
```

**Fix:**
```dart
// ✅ CORRECT
final myRepoProvider = FutureProvider<MyRepository>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return MyRepository(prefs);
});
```

## Quick Fixes Checklist

- [ ] Search your entire codebase for: `as SharedPreferences`
- [ ] Search for: `watch(sharedPreferencesProvider)` (without `.future`)
- [ ] Check all files that watch `sharedPreferencesProvider`:
  - Are they in FutureProviders? → Use `.future`
  - Are they in StateNotifierProviders? → Use `.maybeWhen()`
  - Are they in Widgets? → Use `.when()`

## Search Commands

```powershell
# PowerShell - Search in lib folder
Get-ChildItem -Path "lib" -Recurse -Include "*.dart" | 
  Select-String -Pattern "as SharedPreferences" -ErrorAction Ignore

Get-ChildItem -Path "lib" -Recurse -Include "*.dart" | 
  Select-String -Pattern "watch\(sharedPreferencesProvider\)(?!\.future)" -ErrorAction Ignore
```

Or using ripgrep (if installed):
```bash
rg 'as SharedPreferences' lib/
rg 'watch\(sharedPreferencesProvider\)(?!\.future)' lib/
```

## Verification Steps

After identifying and fixing the issue:

1. **Run pub get:**
   ```bash
   flutter pub get
   ```

2. **Run analyzer:**
   ```bash
   flutter analyze
   ```

3. **Check for compile errors:**
   ```bash
   dart analyze --no-hints
   ```

4. **Run your app:**
   ```bash
   flutter run
   ```

## Prevention Tips

1. **Always use `.future` suffix in FutureProviders:**
   ```dart
   final something = await ref.watch(futureProvider.future);
   ```

2. **Use pattern matching in Widgets:**
   ```dart
   prefsAsync.when(
     data: (prefs) => MyWidget(),
     loading: () => LoadingWidget(),
     error: (err, _) => ErrorWidget(),
   )
   ```

3. **Use `maybeWhen` for safe extraction in Providers:**
   ```dart
   final value = asyncValue.maybeWhen(
     data: (data) => data,
     orElse: () => null,
   );
   ```

## Next Steps

1. Identify the exact file with the error from your IDE's error output
2. Use the scenarios above to fix the specific pattern
3. Run `flutter analyze` to verify no more type errors
4. Test your app thoroughly
5. Commit the fix to your repository

---

**Need help?** Check the RIVERPOD_ASYNCDATA_FIX_GUIDE.md for more detailed information on Riverpod patterns.