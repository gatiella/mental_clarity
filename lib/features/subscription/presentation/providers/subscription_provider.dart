import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mental_clarity_dashboard/core/services/subscription_service.dart';

// ─── State ───────────────────────────────────────────────────────────────────

class SubscriptionState {
  final bool isPro;
  final bool isLoading;
  final String? errorMessage;
  final bool activationSuccess;

  const SubscriptionState({
    this.isPro = false,
    this.isLoading = false,
    this.errorMessage,
    this.activationSuccess = false,
  });

  SubscriptionState copyWith({
    bool? isPro,
    bool? isLoading,
    String? errorMessage,
    bool? activationSuccess,
  }) =>
      SubscriptionState(
        isPro: isPro ?? this.isPro,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: errorMessage,
        activationSuccess: activationSuccess ?? false,
      );
}

// ─── Notifier ────────────────────────────────────────────────────────────────

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  SubscriptionNotifier() : super(const SubscriptionState()) {
    _init();
  }

  Future<void> _init() async {
    SubscriptionService.instance.onProStatusChanged = (isPro) {
      if (mounted) state = state.copyWith(isPro: isPro);
    };
    await SubscriptionService.instance.initialize();
    if (mounted) {
      state = state.copyWith(isPro: SubscriptionService.instance.isPro);
    }
  }

  /// Activate with email + license code
  Future<void> activate(String email, String code) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final result = await SubscriptionService.instance.activateLicense(email, code);
    if (mounted) {
      if (result.success) {
        state = state.copyWith(isPro: true, isLoading: false, activationSuccess: true);
      } else {
        state = state.copyWith(isLoading: false, errorMessage: result.errorMessage);
      }
    }
  }

  /// Restore previously saved license from device storage
  Future<void> restore() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final success = await SubscriptionService.instance.restoreLicense();
    if (mounted) {
      state = state.copyWith(
        isPro: success,
        isLoading: false,
        errorMessage: success ? null : 'No saved license found on this device.',
      );
    }
  }

  void clearError() => state = state.copyWith(errorMessage: null);
}

// ─── Providers ───────────────────────────────────────────────────────────────

final subscriptionProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionState>(
  (ref) => SubscriptionNotifier(),
);

/// Convenience — use anywhere in the app for quick Pro checks
final isProProvider = Provider<bool>(
  (ref) => ref.watch(subscriptionProvider).isPro,
);