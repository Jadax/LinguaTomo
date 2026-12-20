import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:linguatomo/config/storage_keys.dart';
import 'package:linguatomo/providers/membership_state.dart';
import 'package:linguatomo/providers/photo_quota_state.dart';
import 'package:linguatomo/services/billing_service.dart';
import 'package:linguatomo/views/plus_view.dart';

class _FakeBillingService implements BillingService {
  _FakeBillingService({this.supported = true});

  final bool supported;
  Set<String> activeIds = <String>{};
  List<PlusOffer> offers = <PlusOffer>[];
  final List<PlusOffer> bought = <PlusOffer>[];
  int restoreCalls = 0;
  final StreamController<PlusPurchaseEvent> _events =
      StreamController<PlusPurchaseEvent>.broadcast();

  @override
  bool get isSupported => supported;

  @override
  Stream<PlusPurchaseEvent> get purchaseEvents => _events.stream;

  @override
  Future<List<PlusOffer>> loadOffers() async => offers;

  @override
  Future<void> buy(PlusOffer offer) async {
    bought.add(offer);
    activeIds = {offer.productId};
    _events.add(PlusPurchaseEvent(type: PlusPurchaseEventType.granted, kind: offer.kind));
  }

  @override
  Future<void> restore() async {
    restoreCalls++;
  }

  @override
  Future<Set<String>?> activeProductIds() async => activeIds;

  void emit(PlusPurchaseEvent event) => _events.add(event);

  @override
  void dispose() {
    _events.close();
  }
}

ProductDetails _product(String id, String price) => ProductDetails(
  id: id,
  title: 'LinguaTomo Plus',
  description: 'Optional Plus membership',
  price: price,
  rawPrice: 9.99,
  currencyCode: 'EUR',
);

List<PlusOffer> _sampleOffers() => [
  PlusOffer(
    kind: PlusPlanKind.yearly,
    productId: 'linguatomo_plus',
    priceLabel: '€24.99',
    rawProduct: _product('linguatomo_plus', '€24.99'),
    basePlanId: 'yearly',
    offerId: 'free-trial',
    hasFreeTrial: true,
    trialPeriod: '7-day',
  ),
  PlusOffer(
    kind: PlusPlanKind.lifetime,
    productId: 'linguatomo_plus_lifetime',
    priceLabel: '€49.99',
    rawProduct: _product('linguatomo_plus_lifetime', '€49.99'),
  ),
];

Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  group('membership entitlement', () {
    late Directory hiveDirectory;

    setUp(() async {
      hiveDirectory = Directory.systemTemp.createTempSync('linguatomo_plus_');
      Hive.init(hiveDirectory.path);
      await Hive.openBox<dynamic>(StorageKeys.userData);
    });

    tearDown(() async {
      await Hive.close();
      if (hiveDirectory.existsSync()) {
        hiveDirectory.deleteSync(recursive: true);
      }
    });

    test('purchase grants Plus and survives a provider restart', () async {
      final billing = _FakeBillingService();
      var container = ProviderContainer(
        overrides: [billingServiceProvider.overrideWithValue(billing)],
      );
      await _settle();
      expect(container.read(membershipProvider).isPlus, isFalse);
      expect(container.read(membershipProvider).lifetime, isFalse);

      final offer = _sampleOffers().first;
      final error = await container
          .read(membershipProvider.notifier)
          .purchase(offer);
      expect(error, isNull);
      await _settle();
      expect(container.read(membershipProvider).isPlus, isTrue);
      expect(billing.bought.single.kind, PlusPlanKind.yearly);

      container.dispose();
      container = ProviderContainer(
        overrides: [billingServiceProvider.overrideWithValue(billing)],
      );
      expect(container.read(membershipProvider).isPlus, isTrue);
      await _settle();
      expect(container.read(membershipProvider).isPlus, isTrue);
      container.dispose();
    });

    test('lifetime store purchase upgrades and never downgrades', () async {
      final billing = _FakeBillingService()
        ..activeIds = {'linguatomo_plus_lifetime'};
      final container = ProviderContainer(
        overrides: [billingServiceProvider.overrideWithValue(billing)],
      );
      container.read(membershipProvider);
      await _settle();
      expect(container.read(membershipProvider).isPlus, isTrue);
      expect(container.read(membershipProvider).lifetime, isTrue);
      container.dispose();
    });

    test('authoritative empty store ownership revokes cached Plus', () async {
      final billing = _FakeBillingService()
        ..activeIds = {'linguatomo_plus'};
      final container = ProviderContainer(
        overrides: [billingServiceProvider.overrideWithValue(billing)],
      );
      container.read(membershipProvider);
      await _settle();
      expect(container.read(membershipProvider).isPlus, isTrue);

      billing.activeIds = <String>{};
      final active = await container
          .read(membershipProvider.notifier)
          .refreshMembership();
      expect(active, isFalse);
      expect(container.read(membershipProvider).isPlus, isFalse);
      container.dispose();
    });
  });

  group('photo grading quota', () {
    test('free plan gets 3 checks a day and resets the next day', () async {
      final container = ProviderContainer();
      final day = DateTime(2026, 12, 20, 10);
      final notifier = container.read(photoQuotaProvider.notifier);
      expect(notifier.remaining(now: day), 3);

      await notifier.consume(now: day);
      await notifier.consume(now: day);
      await notifier.consume(now: day);
      expect(notifier.remaining(now: day), 0);

      await notifier.consume(now: day);
      expect(notifier.remaining(now: day), 0);

      expect(notifier.remaining(now: day.add(const Duration(days: 1))), 3);
      await notifier.consume(now: day.add(const Duration(days: 1)));
      expect(
        notifier.remaining(now: day.add(const Duration(days: 1))),
        2,
      );
      container.dispose();
    });
  });

  group('Plus paywall UI', () {
    testWidgets('shows store prices and grants Plus after purchase', (
      tester,
    ) async {
      final billing = _FakeBillingService()..offers = _sampleOffers();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [billingServiceProvider.overrideWithValue(billing)],
          child: const MaterialApp(home: PlusView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('LinguaTomo Plus'), findsOneWidget);
      expect(find.text('€24.99'), findsOneWidget);
      expect(find.text('7-day free, then €24.99'), findsOneWidget);
      expect(find.text('Get Lifetime'), findsOneWidget);

      await tester.ensureVisible(find.text('Choose Yearly'));
      await tester.tap(find.text('Choose Yearly'));
      await tester.pumpAndSettle();

      expect(billing.bought.single.kind, PlusPlanKind.yearly);
      expect(find.textContaining('active member'), findsOneWidget);
    });

    testWidgets('unsupported desktop/web shows a clear billing notice', (
      tester,
    ) async {
      final billing = _FakeBillingService(supported: false);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [billingServiceProvider.overrideWithValue(billing)],
          child: const MaterialApp(home: PlusView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Billing lives in the Android and iOS apps'), findsOneWidget);
      expect(find.text('Restore purchases'), findsNothing);
      expect(find.text('Get Lifetime'), findsNothing);
    });
  });
}
