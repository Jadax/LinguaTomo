/// Product identifiers and free-tier limits for LinguaTomo Plus.
///
/// These values must stay in sync with the products configured in Google Play
/// Console (and, when iOS billing is enabled, App Store Connect):
/// - Subscription product: `linguatomo_plus`
///   - Base plans: `monthly`, `yearly`
///   - Offer (yearly recommended): 7-day free trial, then yearly price
/// - One-time product (non-consumable): `linguatomo_plus_lifetime`
///
/// The core Japanese course stays free forever. Plus is strictly additive:
/// unlimited photo handwriting checks, cross-device cloud backup and sync,
/// and a supporter badge on the Passport.
abstract final class MonetizationConfig {
  static const subscriptionProductId = 'linguatomo_plus';
  static const lifetimeProductId = 'linguatomo_plus_lifetime';

  static const monthlyBasePlanId = 'monthly';
  static const yearlyBasePlanId = 'yearly';
  static const yearlyTrialOfferId = 'free-trial';

  static const freePhotoChecksPerDay = 3;

  static const productIds = <String>{
    subscriptionProductId,
    lifetimeProductId,
  };
}
