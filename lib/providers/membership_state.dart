import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/local_store.dart';
import '../config/monetization_config.dart';
import '../services/billing_service.dart';

class MembershipState {
  const MembershipState({
    this.isPlus = false,
    this.lifetime = false,
    this.since,
  });

  final bool isPlus;
  final bool lifetime;
  final DateTime? since;

  static const free = MembershipState();

  @override
  bool operator ==(Object other) =>
      other is MembershipState &&
      other.isPlus == isPlus &&
      other.lifetime == lifetime &&
      other.since == since;

  @override
  int get hashCode => Object.hash(isPlus, lifetime, since);
}

/// Owns the learner's Plus entitlement. The entitlement is cached locally so
/// Plus features keep working offline; the store is consulted whenever it can
/// answer (and never blocks free local learning when it cannot).
class MembershipNotifier extends Notifier<MembershipState> {
  static const _key = 'plus_membership_v1';
  StreamSubscription<PlusPurchaseEvent>? _events;
  bool _bootstrapped = false;

  BillingService get _billing => ref.read(billingServiceProvider);

  @override
  MembershipState build() {
    ref.onDispose(() {
      _events?.cancel();
      _events = null;
    });
    final cached = _readCache();
    if (_billing.isSupported) {
      Future<void>.microtask(_bootstrap);
    }
    return cached;
  }

  Future<void> _bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    _events = _billing.purchaseEvents.listen(_onEvent);
    await refreshMembership();
  }

  MembershipState _readCache() {
    final raw = localStore?.get(_key);
    if (raw is! Map || raw['isPlus'] != true) return MembershipState.free;
    return MembershipState(
      isPlus: true,
      lifetime: raw['lifetime'] == true,
      since: DateTime.tryParse('${raw['since'] ?? ''}'),
    );
  }

  Future<void> _persist(MembershipState value) async {
    if (!value.isPlus) {
      await localStore?.delete(_key);
      return;
    }
    await localStore?.put(_key, {
      'isPlus': true,
      'lifetime': value.lifetime,
      'since': (value.since ?? DateTime.now()).toIso8601String(),
    });
  }

  Future<void> _grant({required bool lifetime}) async {
    if (state.isPlus && (state.lifetime || !lifetime)) return;
    final next = MembershipState(
      isPlus: true,
      lifetime: lifetime || state.lifetime,
      since: state.since ?? DateTime.now(),
    );
    state = next;
    await _persist(next);
  }

  Future<void> _revoke() async {
    state = MembershipState.free;
    await _persist(state);
  }

  void _onEvent(PlusPurchaseEvent event) {
    if (event.type == PlusPurchaseEventType.granted ||
        event.type == PlusPurchaseEventType.restored) {
      final kind = event.kind;
      if (kind != null) {
        unawaited(_grant(lifetime: kind == PlusPlanKind.lifetime));
      }
    }
  }

  /// Reconciles the cached entitlement with what the store currently owns.
  /// Returns true when Plus is active afterwards.
  Future<bool> refreshMembership() async {
    if (!_billing.isSupported) return state.isPlus;
    try {
      final active = await _billing.activeProductIds();
      if (active == null) {
        // Store cannot answer directly (for example iOS restore or offline):
        // replay owned purchases over the purchase stream instead.
        await _billing.restore();
        return state.isPlus;
      }
      if (active.contains(MonetizationConfig.lifetimeProductId)) {
        await _grant(lifetime: true);
        return true;
      }
      if (active.contains(MonetizationConfig.subscriptionProductId)) {
        await _grant(lifetime: false);
        return true;
      }
      if (active.isEmpty && state.isPlus) {
        // The store answered authoritatively with no active Plus product, so a
        // lapsed subscription or refunded purchase no longer unlocks Plus.
        await _revoke();
      }
      return state.isPlus;
    } catch (_) {
      return state.isPlus;
    }
  }

  /// Starts a store purchase flow. Returns a friendly error message, or null
  /// when the store sheet was opened successfully.
  Future<String?> purchase(PlusOffer offer) async {
    try {
      await _billing.buy(offer);
      return null;
    } on BillingUnavailable catch (error) {
      return error.message;
    } catch (_) {
      return 'Google Play could not start the purchase. Please try again.';
    }
  }

  Future<bool> restorePurchases() async {
    await _billing.restore();
    return refreshMembership();
  }
}

final membershipProvider =
    NotifierProvider<MembershipNotifier, MembershipState>(
      MembershipNotifier.new,
    );
