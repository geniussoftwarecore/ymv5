// ============================================================================
// Connectivity Service - Phase 19
// مراقب الاتصال بالإنترنت مع إعادة محاولة تلقائية
// ============================================================================

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';

/// حالة الاتصال
enum ConnectivityStatus {
  connected, // متصل
  disconnected, // غير متصل
  restoring, // في طريق الاستعادة
}

extension ConnectivityStatusExt on ConnectivityStatus {
  String get label {
    switch (this) {
      case ConnectivityStatus.connected:
        return 'متصل';
      case ConnectivityStatus.disconnected:
        return 'غير متصل';
      case ConnectivityStatus.restoring:
        return 'استعادة الاتصال...';
    }
  }

  String get labelEn {
    switch (this) {
      case ConnectivityStatus.connected:
        return 'Connected';
      case ConnectivityStatus.disconnected:
        return 'Disconnected';
      case ConnectivityStatus.restoring:
        return 'Restoring...';
    }
  }

  bool get isConnected => this == ConnectivityStatus.connected;
  bool get isDisconnected => this == ConnectivityStatus.disconnected;
  bool get isRestoring => this == ConnectivityStatus.restoring;
}

/// Connectivity State Model
class ConnectivityState {
  final ConnectivityStatus status;
  final bool hasInternet;
  final DateTime lastConnected;
  final DateTime? lastDisconnected;
  final int disconnectionDurationSeconds;

  ConnectivityState({
    required this.status,
    required this.hasInternet,
    required this.lastConnected,
    this.lastDisconnected,
    this.disconnectionDurationSeconds = 0,
  });

  ConnectivityState copyWith({
    ConnectivityStatus? status,
    bool? hasInternet,
    DateTime? lastConnected,
    DateTime? lastDisconnected,
    int? disconnectionDurationSeconds,
  }) {
    return ConnectivityState(
      status: status ?? this.status,
      hasInternet: hasInternet ?? this.hasInternet,
      lastConnected: lastConnected ?? this.lastConnected,
      lastDisconnected: lastDisconnected ?? this.lastDisconnected,
      disconnectionDurationSeconds:
          disconnectionDurationSeconds ?? this.disconnectionDurationSeconds,
    );
  }
}

// ============================================================================
// NOTIFIER
// ============================================================================

class ConnectivityNotifier extends StateNotifier<ConnectivityState> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription? _subscription;
  Timer? _durationTimer;

  ConnectivityNotifier()
    : super(
        ConnectivityState(
          status: ConnectivityStatus.connected,
          hasInternet: true,
          lastConnected: DateTime.now(),
        ),
      ) {
    _initialize();
  }

  void _initialize() async {
    // Check initial connectivity
    await _checkConnectivity();

    // Listen for changes
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      _handleConnectivityChange(result);
    });
  }

  void _handleConnectivityChange(ConnectivityResult result) {
    final isConnected = result != ConnectivityResult.none;

    if (isConnected && state.status != ConnectivityStatus.connected) {
      // Connection restored
      state = state.copyWith(
        status: ConnectivityStatus.connected,
        hasInternet: true,
        lastConnected: DateTime.now(),
      );
      _durationTimer?.cancel();
    } else if (!isConnected &&
        state.status != ConnectivityStatus.disconnected) {
      // Connection lost
      state = state.copyWith(
        status: ConnectivityStatus.disconnected,
        hasInternet: false,
        lastDisconnected: DateTime.now(),
      );
      _startDurationTimer();
    }
  }

  void _startDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.status == ConnectivityStatus.disconnected) {
        final duration = DateTime.now().difference(
          state.lastDisconnected ?? DateTime.now(),
        );
        state = state.copyWith(
          disconnectionDurationSeconds: duration.inSeconds,
        );
      }
    });
  }

  Future<void> _checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _handleConnectivityChange(result);
    } catch (e) {
      // Ignore errors
    }
  }

  void manualRefresh() async {
    await _checkConnectivity();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _durationTimer?.cancel();
    super.dispose();
  }
}

// ============================================================================
// PROVIDERS
// ============================================================================

final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, ConnectivityState>((ref) {
      return ConnectivityNotifier();
    });

final isConnectedProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider).hasInternet;
});

final connectivityStatusProvider = Provider<ConnectivityStatus>((ref) {
  return ref.watch(connectivityProvider).status;
});

final disconnectionDurationProvider = Provider<Duration>((ref) {
  final state = ref.watch(connectivityProvider);
  return Duration(seconds: state.disconnectionDurationSeconds);
});

final lastDisconnectedProvider = Provider<DateTime?>((ref) {
  return ref.watch(connectivityProvider).lastDisconnected;
});
