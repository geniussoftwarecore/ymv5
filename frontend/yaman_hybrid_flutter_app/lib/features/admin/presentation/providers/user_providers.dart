import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/repository_providers.dart';
import '../../../../shared/models/user_model.dart';
import '../../data/models/user_model.dart' as user_requests;
import '../../data/repositories/user_repository.dart';

/// User Repository Provider
final userRepositoryProvider = Provider<UserRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return UserRepository(dio: dio);
});

/// Users List State Notifier
class UsersListNotifier extends StateNotifier<AsyncValue<List<UserModel>>> {
  final UserRepository repository;
  UsersListNotifier(this.repository) : super(const AsyncValue.loading());

  Future<void> fetchUsers({
    int skip = 0,
    int limit = 10,
    UserRole? role,
    UserStatus? status,
    String? search,
  }) async {
    state = const AsyncValue.loading();
    try {
      final users = await repository.getUsers(
        skip: skip,
        limit: limit,
        role: role,
        status: status,
        search: search,
      );
      state = AsyncValue.data(users);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addUser(UserModel user) async {
    final currentState = state;
    if (currentState is AsyncData<List<UserModel>>) {
      final users = [...currentState.value, user];
      state = AsyncValue.data(users);
    }
  }

  Future<void> removeUser(int userId) async {
    final currentState = state;
    if (currentState is AsyncData<List<UserModel>>) {
      final users = currentState.value.where((u) => u.id != userId).toList();
      state = AsyncValue.data(users);
    }
  }

  Future<void> updateUserInList(UserModel updatedUser) async {
    final currentState = state;
    if (currentState is AsyncData<List<UserModel>>) {
      final users = currentState.value
          .map((u) => u.id == updatedUser.id ? updatedUser : u)
          .toList();
      state = AsyncValue.data(users);
    }
  }
}

/// Users List Provider
final usersListProvider =
    StateNotifierProvider<UsersListNotifier, AsyncValue<List<UserModel>>>((
      ref,
    ) {
      final repository = ref.watch(userRepositoryProvider);
      return UsersListNotifier(repository);
    });

/// Pagination State
class PaginationState {
  final int page;
  final int pageSize;
  final String? searchQuery;
  final UserRole? roleFilter;
  final UserStatus? statusFilter;

  PaginationState({
    this.page = 0,
    this.pageSize = 10,
    this.searchQuery,
    this.roleFilter,
    this.statusFilter,
  });

  PaginationState copyWith({
    int? page,
    int? pageSize,
    String? searchQuery,
    UserRole? roleFilter,
    UserStatus? statusFilter,
  }) {
    return PaginationState(
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      searchQuery: searchQuery ?? this.searchQuery,
      roleFilter: roleFilter ?? this.roleFilter,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }
}

class PaginationNotifier extends StateNotifier<PaginationState> {
  final UserRepository repository;
  final UsersListNotifier usersListNotifier;

  PaginationNotifier({
    required this.repository,
    required this.usersListNotifier,
  }) : super(PaginationState());

  void setPage(int page) {
    state = state.copyWith(page: page);
    _loadUsers();
  }

  void setPageSize(int pageSize) {
    state = state.copyWith(pageSize: pageSize, page: 0);
    _loadUsers();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query.isEmpty ? null : query, page: 0);
    _loadUsers();
  }

  void setRoleFilter(UserRole? role) {
    state = state.copyWith(roleFilter: role, page: 0);
    _loadUsers();
  }

  void setStatusFilter(UserStatus? status) {
    state = state.copyWith(statusFilter: status, page: 0);
    _loadUsers();
  }

  void resetFilters() {
    state = PaginationState();
    _loadUsers();
  }

  void _loadUsers() {
    usersListNotifier.fetchUsers(
      skip: state.page * state.pageSize,
      limit: state.pageSize,
      role: state.roleFilter,
      status: state.statusFilter,
      search: state.searchQuery,
    );
  }
}

/// Pagination Provider
final paginationProvider =
    StateNotifierProvider<PaginationNotifier, PaginationState>((ref) {
      final repository = ref.watch(userRepositoryProvider);
      final usersListNotifier = ref.watch(usersListProvider.notifier);
      return PaginationNotifier(
        repository: repository,
        usersListNotifier: usersListNotifier,
      );
    });

/// Selected User Provider
final selectedUserProvider = StateProvider<UserModel?>((ref) => null);

/// User Form State for Add/Edit
class UserFormState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSuccess;

  UserFormState({
    this.isLoading = false,
    this.errorMessage,
    this.isSuccess = false,
  });

  UserFormState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool? isSuccess,
  }) {
    return UserFormState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class UserFormNotifier extends StateNotifier<UserFormState> {
  final UserRepository repository;
  final UsersListNotifier usersListNotifier;

  UserFormNotifier({required this.repository, required this.usersListNotifier})
    : super(UserFormState());

  Future<bool> createUser(user_requests.CreateUserRequest request) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final newUser = await repository.createUser(request);
      await usersListNotifier.addUser(newUser);
      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        isSuccess: false,
      );
      return false;
    }
  }

  Future<bool> updateUser(
    int userId,
    user_requests.UpdateUserRequest request,
  ) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final updatedUser = await repository.updateUser(userId, request);
      await usersListNotifier.updateUserInList(updatedUser);
      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        isSuccess: false,
      );
      return false;
    }
  }

  Future<bool> disableUser(int userId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.disableUser(userId);
      // Refresh the users list after disabling
      await Future.delayed(const Duration(milliseconds: 500));
      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        isSuccess: false,
      );
      return false;
    }
  }

  Future<bool> deleteUserPermanently(int userId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await repository.deleteUserPermanently(userId);
      await usersListNotifier.removeUser(userId);
      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
        isSuccess: false,
      );
      return false;
    }
  }

  void resetState() {
    state = UserFormState();
  }
}

/// User Form Provider
final userFormProvider = StateNotifierProvider<UserFormNotifier, UserFormState>(
  (ref) {
    final repository = ref.watch(userRepositoryProvider);
    final usersListNotifier = ref.watch(usersListProvider.notifier);
    return UserFormNotifier(
      repository: repository,
      usersListNotifier: usersListNotifier,
    );
  },
);

/// User Statistics Provider
final userStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repository = ref.watch(userRepositoryProvider);
  return repository.getUserStats();
});

/// Current User Provider (for checking if user is SuperAdmin)
final currentUserProvider = StateProvider<UserModel?>((ref) => null);

/// Can Delete Permanently Provider
final canDeletePermanentlyProvider = Provider<bool>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  return currentUser?.role == UserRole.admin;
});
