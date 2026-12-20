import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../config/monetization_config.dart';

enum PlusPlanKind { monthly, yearly, lifetime }

/// A purchasable Plus plan, normalised across stores from the store's own
/// localized [ProductDetails] so the paywall always shows the real price.
class PlusOffer {
  const PlusOffer({
    required this.kind,
    required this.productId,
    required this.priceLabel,
    required this.rawProduct,
    this.basePlanId,
    this.offerId,
    this.hasFreeTrial = false,
    this.trialPeriod,
  });

  final PlusPlanKind kind;
  final String productId;
  final String priceLabel;
  final ProductDetails rawProduct;
  final String? basePlanId;
  final String? offerId;
  final bool hasFreeTrial;

  /// Human-friendly trial length, e.g. "7-day".
  final String? trialPeriod;

  String get title => switch (kind) {
    PlusPlanKind.yearly => 'Yearly',
    PlusPlanKind.monthly => 'Monthly',
    PlusPlanKind.lifetime => 'Lifetime',
  };

  String get subtitle => switch (kind) {
    PlusPlanKind.yearly => 'Best value — one yearly payment',
    PlusPlanKind.monthly => 'Flexible — cancel anytime',
    PlusPlanKind.lifetime => 'One payment, yours for good',
  };

  String? get trialLabel => hasFreeTrial
      ? '${trialPeriod ?? 'Free trial'} free, then $priceLabel'
      : null;
}

enum PlusPurchaseEventType { granted, restored, pending, canceled, error }

class PlusPurchaseEvent {
  const PlusPurchaseEvent({
    required this.type,
    this.kind,
    this.message,
  });

  final PlusPurchaseEventType type;
  final PlusPlanKind? kind;
  final String? message;
}

class BillingUnavailable implements Exception {
  const BillingUnavailable(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Billing boundary the rest of the app depends on. Tests and unsupported
/// platforms can provide their own implementation without touching plugins.
abstract class BillingService {
  /// True only where a store backend can actually be reached (Android/iOS).
  bool get isSupported;

  /// Real-time purchase outcomes from the store.
  Stream<PlusPurchaseEvent> get purchaseEvents;

  /// Queries localized Plus offers. Throws [BillingUnavailable] when the store
  /// is unreachable (for example, no Play Store account or offline).
  Future<List<PlusOffer>> loadOffers();

  Future<void> buy(PlusOffer offer);

  /// Asks the store to replay owned purchases on [purchaseEvents].
  Future<void> restore();

  /// Returns the product IDs the store currently considers owned, or `null`
  /// when the store cannot answer (offline, unsupported platform). Callers
  /// keep cached entitlements when `null` is returned so offline learning is
  /// never punished.
  Future<Set<String>?> activeProductIds();

  void dispose();
}

/// Google Play / App Store implementation backed by `in_app_purchase`.
class StoreBillingService implements BillingService {
  StoreBillingService() {
    if (isSupported) {
      _purchaseSubscription = _iap.purchaseStream.listen(_handlePurchases);
    }
  }

  final StreamController<PlusPurchaseEvent> _events =
      StreamController<PlusPurchaseEvent>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  bool _disposed = false;

  InAppPurchase get _iap => InAppPurchase.instance;

  @override
  bool get isSupported {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<PlusPurchaseEvent> get purchaseEvents => _events.stream;

  @override
  Future<List<PlusOffer>> loadOffers() async {
    if (!isSupported) {
      throw const BillingUnavailable(
        'LinguaTomo Plus billing is available in the Android and iOS apps.',
      );
    }
    final ProductDetailsResponse response;
    try {
      response = await _iap
          .queryProductDetails(MonetizationConfig.productIds)
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      throw const BillingUnavailable(
        'Google Play could not be reached right now. Please try again when you are online.',
      );
    }
    if (response.error != null) {
      throw BillingUnavailable(
        response.error!.message.isNotEmpty
            ? response.error!.message
            : 'Google Play could not load the Plus plans right now.',
      );
    }
    if (response.notFoundIDs.isNotEmpty && response.productDetails.isEmpty) {
      throw const BillingUnavailable(
        'The Plus plans are not available in this build yet.',
      );
    }

    final best = <PlusPlanKind, PlusOffer>{};
    for (final product in response.productDetails) {
      if (product is GooglePlayProductDetails) {
        final offer = _offerFromGooglePlay(product);
        if (offer == null) continue;
        final existing = best[offer.kind];
        if (existing == null ||
            (offer.hasFreeTrial && !existing.hasFreeTrial) ||
            (offer.hasFreeTrial == existing.hasFreeTrial &&
                offer.offerId == null &&
                existing.offerId != null)) {
          best[offer.kind] = offer;
        }
      } else {
        final offer = _offerFromGeneric(product);
        if (offer != null) best[offer.kind] = offer;
      }
    }
    return [
      if (best[PlusPlanKind.yearly] != null) best[PlusPlanKind.yearly]!,
      if (best[PlusPlanKind.monthly] != null) best[PlusPlanKind.monthly]!,
      if (best[PlusPlanKind.lifetime] != null) best[PlusPlanKind.lifetime]!,
    ];
  }

  static PlusOffer? _offerFromGooglePlay(GooglePlayProductDetails product) {
    if (product.id == MonetizationConfig.lifetimeProductId) {
      return PlusOffer(
        kind: PlusPlanKind.lifetime,
        productId: product.id,
        priceLabel: product.price,
        rawProduct: product,
      );
    }
    if (product.id != MonetizationConfig.subscriptionProductId) return null;
    final index = product.subscriptionIndex;
    final offers = product.productDetails.subscriptionOfferDetails;
    if (index == null || offers == null || index >= offers.length) {
      return null;
    }
    final detail = offers[index];
    final kind = switch (detail.basePlanId) {
      MonetizationConfig.yearlyBasePlanId => PlusPlanKind.yearly,
      MonetizationConfig.monthlyBasePlanId => PlusPlanKind.monthly,
      _ => null,
    };
    if (kind == null) return null;

    final phases = detail.pricingPhases;
    final hasTrial =
        phases.length > 1 && phases.first.priceAmountMicros == 0;
    final ongoingPrice = phases.isNotEmpty ? phases.last.formattedPrice : product.price;
    final trialPeriod = hasTrial
        ? _friendlyPeriod(phases.first.billingPeriod)
        : null;
    return PlusOffer(
      kind: kind,
      productId: product.id,
      priceLabel: ongoingPrice,
      rawProduct: product,
      basePlanId: detail.basePlanId,
      offerId: detail.offerId,
      hasFreeTrial: hasTrial,
      trialPeriod: trialPeriod,
    );
  }

  static PlusOffer? _offerFromGeneric(ProductDetails product) {
    if (product.id == MonetizationConfig.lifetimeProductId) {
      return PlusOffer(
        kind: PlusPlanKind.lifetime,
        productId: product.id,
        priceLabel: product.price,
        rawProduct: product,
      );
    }
    final lower = product.id.toLowerCase();
    if (lower.contains('year') || lower.contains('annual')) {
      return PlusOffer(
        kind: PlusPlanKind.yearly,
        productId: product.id,
        priceLabel: product.price,
        rawProduct: product,
      );
    }
    if (lower.contains('month')) {
      return PlusOffer(
        kind: PlusPlanKind.monthly,
        productId: product.id,
        priceLabel: product.price,
        rawProduct: product,
      );
    }
    return null;
  }

  static String _friendlyPeriod(String iso) {
    final match = RegExp(r'^P(\d+)([DWM])$').firstMatch(iso);
    if (match == null) return 'Free trial';
    final amount = match.group(1);
    final unit = switch (match.group(2)) {
      'D' => 'day',
      'W' => 'week',
      'M' => 'month',
      _ => 'day',
    };
    return '$amount-$unit';
  }

  static PlusPlanKind? _kindForProductId(String productId) {
    if (productId == MonetizationConfig.lifetimeProductId) {
      return PlusPlanKind.lifetime;
    }
    if (productId == MonetizationConfig.subscriptionProductId) {
      // The store reports one product ID for subscriptions regardless of base
      // plan; callers only need to know it is a recurring Plus plan.
      return PlusPlanKind.monthly;
    }
    final lower = productId.toLowerCase();
    if (lower.contains('lifetime')) return PlusPlanKind.lifetime;
    if (lower.contains('year') || lower.contains('annual')) {
      return PlusPlanKind.yearly;
    }
    if (lower.contains('month')) return PlusPlanKind.monthly;
    return null;
  }

  @override
  Future<void> buy(PlusOffer offer) async {
    if (!isSupported) {
      throw const BillingUnavailable(
        'LinguaTomo Plus billing is available in the Android and iOS apps.',
      );
    }
    final bool launched;
    try {
      launched = await _iap
          .buyNonConsumable(
            purchaseParam: PurchaseParam(productDetails: offer.rawProduct),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const BillingUnavailable(
        'Google Play could not start the purchase. Please try again.',
      );
    }
    if (!launched) {
      throw const BillingUnavailable(
        'Google Play could not start the purchase. Please try again.',
      );
    }
  }

  @override
  Future<void> restore() async {
    if (!isSupported) return;
    try {
      await _iap.restorePurchases().timeout(const Duration(seconds: 8));
    } catch (_) {
      // Restores are best-effort; cached access is never dropped on failure.
    }
  }

  @override
  Future<Set<String>?> activeProductIds() async {
    if (!isSupported) return null;
    if (Platform.isAndroid) {
      try {
        final addition = _iap
            .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
        final result = await addition
            .queryPastPurchases()
            .timeout(const Duration(seconds: 8));
        if (result.error != null) return null;
        return {
          for (final purchase in result.pastPurchases)
            if (purchase.status == PurchaseStatus.purchased ||
                purchase.status == PurchaseStatus.restored)
              purchase.productID,
        };
      } catch (_) {
        return null;
      }
    }
    // iOS has no direct query through the unified API; let restorePurchases
    // replay owned purchases over the stream instead.
    return null;
  }

  Future<void> _handlePurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (_disposed) return;
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _emit(PlusPurchaseEvent(type: PlusPurchaseEventType.pending));
        case PurchaseStatus.canceled:
          _emit(PlusPurchaseEvent(type: PlusPurchaseEventType.canceled));
        case PurchaseStatus.error:
          _emit(
            PlusPurchaseEvent(
              type: PlusPurchaseEventType.error,
              message: purchase.error?.message.isNotEmpty == true
                  ? purchase.error!.message
                  : 'The purchase did not complete. Nothing was charged.',
            ),
          );
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final kind = _kindForProductId(purchase.productID);
          if (purchase.pendingCompletePurchase) {
            try {
              await _iap.completePurchase(purchase);
            } catch (_) {
              // Acknowledgement retries automatically on the next launch.
            }
          }
          if (kind != null) {
            _emit(
              PlusPurchaseEvent(
                type: purchase.status == PurchaseStatus.restored
                    ? PlusPurchaseEventType.restored
                    : PlusPurchaseEventType.granted,
                kind: kind,
              ),
            );
          }
      }
    }
  }

  void _emit(PlusPurchaseEvent event) {
    if (!_disposed) _events.add(event);
  }

  @override
  void dispose() {
    _disposed = true;
    _purchaseSubscription?.cancel();
    _events.close();
  }
}

final billingServiceProvider = Provider<BillingService>((ref) {
  final service = StoreBillingService();
  ref.onDispose(service.dispose);
  return service;
});
