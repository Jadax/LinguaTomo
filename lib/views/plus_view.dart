import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/monetization_config.dart';
import '../providers/membership_state.dart';
import '../services/billing_service.dart';
import '../theme/app_theme.dart';
import '../widgets/leo_sprite.dart';

Future<void> openPlus(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const PlusView()),
  );
}

/// The optional LinguaTomo Plus membership page. Deliberately calm: no fake
/// countdowns, no hidden costs, no blocked core lessons. Prices come from the
/// store in the learner's local currency.
class PlusView extends ConsumerStatefulWidget {
  const PlusView({super.key});

  @override
  ConsumerState<PlusView> createState() => _PlusViewState();
}

class _PlusViewState extends ConsumerState<PlusView> {
  List<PlusOffer> _offers = const [];
  bool _loading = false;
  bool _storeUnavailable = false;
  bool _restoring = false;
  PlusPlanKind? _busyKind;
  String? _message;
  StreamSubscription<PlusPurchaseEvent>? _purchaseSubscription;

  BillingService get _billing => ref.read(billingServiceProvider);

  @override
  void initState() {
    super.initState();
    if (_billing.isSupported) {
      _purchaseSubscription = _billing.purchaseEvents.listen(_onPurchaseEvent);
      _loadOffers();
    }
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadOffers() async {
    if (!_billing.isSupported) return;
    setState(() {
      _loading = true;
      _storeUnavailable = false;
    });
    try {
      final offers = await _billing.loadOffers();
      if (!mounted) return;
      setState(() {
        _offers = offers;
        _loading = false;
        _storeUnavailable = offers.isEmpty;
        if (offers.isEmpty) {
          _message =
              'The Plus plans are not available in this build yet. Please try again shortly.';
        }
      });
    } on BillingUnavailable catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _storeUnavailable = true;
        _message = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _storeUnavailable = true;
        _message =
            'Google Play could not load the Plus plans right now. Please try again when you are online.';
      });
    }
  }

  void _onPurchaseEvent(PlusPurchaseEvent event) {
    if (!mounted) return;
    switch (event.type) {
      case PlusPurchaseEventType.pending:
        setState(() {
          _message = 'Waiting for Google Play to confirm your purchase…';
        });
      case PlusPurchaseEventType.canceled:
        setState(() {
          _busyKind = null;
          _message = 'Purchase cancelled. Nothing was charged.';
        });
      case PlusPurchaseEventType.error:
        setState(() {
          _busyKind = null;
          _message =
              event.message ??
              'The purchase did not complete. Nothing was charged.';
        });
      case PlusPurchaseEventType.granted:
      case PlusPurchaseEventType.restored:
        setState(() {
          _busyKind = null;
          _message = 'Welcome to LinguaTomo Plus — thank you for supporting Leo.';
        });
    }
  }

  Future<void> _buy(PlusOffer offer) async {
    setState(() {
      _busyKind = offer.kind;
      _message = null;
    });
    final error = await ref.read(membershipProvider.notifier).purchase(offer);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busyKind = null;
        _message = error;
      });
    }
  }

  Future<void> _restore() async {
    setState(() {
      _restoring = true;
      _message = null;
    });
    final active =
        await ref.read(membershipProvider.notifier).restorePurchases();
    if (!mounted) return;
    setState(() {
      _restoring = false;
      _message = active
          ? 'Your LinguaTomo Plus membership has been restored.'
          : 'No active LinguaTomo Plus purchase was found for this store account.';
    });
  }

  Future<void> _manageSubscription() async {
    final uri = Uri.parse(
      'https://play.google.com/store/account/subscriptions'
      '?sku=${MonetizationConfig.subscriptionProductId}'
      '&package=com.astraiva.linguatomo',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        setState(() {
          _message =
              'Open Google Play → Menu → Subscriptions to manage LinguaTomo Plus.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final membership = ref.watch(membershipProvider);
    final billingSupported = _billing.isSupported;
    return Scaffold(
      appBar: AppBar(title: const Text('LinguaTomo Plus')),
      body: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeroCard(isPlus: membership.isPlus),
            const SizedBox(height: 14),
            if (membership.isPlus)
              _MemberCard(
                membership: membership,
                restoring: _restoring,
                onManageSubscription: _manageSubscription,
                onRestore: _restoring ? null : _restore,
              )
            else ...[
              _BenefitsCard(),
              const SizedBox(height: 14),
              if (!billingSupported)
                const _StoreUnsupportedCard()
              else if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 22),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_storeUnavailable)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Google Play did not respond just now.',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Your free course keeps working as normal. You can try loading the plans again.',
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _loadOffers,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                for (final offer in _offers) ...[
                  _OfferCard(
                    offer: offer,
                    busy: _busyKind == offer.kind,
                    enabled: _busyKind == null,
                    onPressed: () => _buy(offer),
                  ),
                  const SizedBox(height: 10),
                ],
                const _FinePrint(),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: _restoring ? null : _restore,
                  icon: const Icon(Icons.restore_rounded),
                  label: Text(
                    _restoring ? 'Checking purchases…' : 'Restore purchases',
                  ),
                ),
              ],
              if (_message != null) ...[
                const SizedBox(height: 10),
                Card(
                  color: AppColors.peach,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      _message!,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ],
            if (membership.isPlus && _message != null) ...[
              const SizedBox(height: 10),
              Card(
                color: AppColors.bambooMist,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    _message!,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Not now — back to learning'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.isPlus});

  final bool isPlus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE8D6), Color(0xFFFFF4E8)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LeoSprite(pose: LeoPose.highFive, size: 74),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPlus ? 'Leo’s Circle' : 'Leo’s Circle — LinguaTomo Plus',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  isPlus
                      ? 'You’re part of the circle keeping LinguaTomo warm, ad-free and independent. Thank you.'
                      : 'The whole core Japanese course stays free forever. Plus is an optional membership that adds thoughtful extras and supports Leo’s development.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.membership,
    required this.restoring,
    required this.onManageSubscription,
    required this.onRestore,
  });

  final MembershipState membership;
  final bool restoring;
  final VoidCallback onManageSubscription;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.bambooMist,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded, color: AppColors.matcha),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    membership.lifetime
                        ? 'LinguaTomo Plus — lifetime member'
                        : 'LinguaTomo Plus — active member',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              membership.lifetime
                  ? 'One payment, yours for good. Thank you for supporting Leo.'
                  : 'Thank you for supporting Leo. Your subscription is managed securely through Google Play.',
            ),
            const SizedBox(height: 12),
            if (!membership.lifetime)
              FilledButton.icon(
                onPressed: onManageSubscription,
                icon: const Icon(Icons.settings_rounded),
                label: const Text('Manage subscription in Google Play'),
              ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: onRestore,
              icon: const Icon(Icons.restore_rounded),
              label: Text(
                restoring ? 'Checking purchases…' : 'Restore purchases',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            Text(
              'What Plus adds',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            SizedBox(height: 10),
            _BenefitRow(
              icon: Icons.camera_alt_rounded,
              title: 'Unlimited Snap & Grade',
              body:
                  'The free plan includes ${MonetizationConfig.freePhotoChecksPerDay} photo handwriting checks a day. Plus makes them unlimited.',
            ),
            SizedBox(height: 10),
            _BenefitRow(
              icon: Icons.cloud_sync_rounded,
              title: 'Cloud backup & sync',
              body:
                  'Back up your progress and continue on another device. Everything still works offline without it.',
            ),
            SizedBox(height: 10),
            _BenefitRow(
              icon: Icons.auto_awesome_rounded,
              title: 'Plus supporter badge',
              body:
                  'A warm little badge on your Passport — and you help keep every core lesson free for everyone.',
            ),
            SizedBox(height: 12),
            Divider(height: 1),
            SizedBox(height: 12),
            Text(
              'Always free, for everyone: the full word course, kana and kanji studio, grammar library, live writing canvas, spaced repetition, lessons and offline learning. No ads. No tracking. No selling your data.',
            ),
          ],
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.persimmon, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(body),
            ],
          ),
        ),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
    required this.busy,
    required this.enabled,
    required this.onPressed,
  });

  final PlusOffer offer;
  final bool busy;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final highlight = offer.kind == PlusPlanKind.yearly;
    return Card(
      color: highlight ? const Color(0xFFFFF3E8) : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    offer.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                ),
                if (highlight)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.persimmon,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Best value',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(offer.subtitle),
            const SizedBox(height: 8),
            Text(
              offer.priceLabel,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
                color: AppColors.charcoal,
              ),
            ),
            if (offer.trialLabel != null) ...[
              const SizedBox(height: 4),
              Text(
                offer.trialLabel!,
                style: const TextStyle(
                  color: AppColors.matcha,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
            const SizedBox(height: 10),
            FilledButton(
              onPressed: enabled ? onPressed : null,
              child: busy
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      offer.kind == PlusPlanKind.lifetime
                          ? 'Get Lifetime'
                          : 'Choose ${offer.title}',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreUnsupportedCard extends StatelessWidget {
  const _StoreUnsupportedCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Billing lives in the Android and iOS apps',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            SizedBox(height: 6),
            Text(
              'LinguaTomo Plus is purchased securely through Google Play in the Android app (and the App Store on iPhone). This web build keeps all core learning free and works offline as usual.',
            ),
          ],
        ),
      ),
    );
  }
}

class _FinePrint extends StatelessWidget {
  const _FinePrint();

  Future<void> _open(BuildContext context, String url) async {
    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the link right now.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the link right now.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Prices are shown by Google Play in your local currency and may change with taxes. Subscriptions renew automatically unless cancelled at least 24 hours before the period ends — manage or cancel anytime in Google Play. Any free trial length and eligibility are shown by Google Play before you confirm. Lifetime is a one-time purchase. The free course stays free.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                onPressed: () => _open(
                  context,
                  'https://astraiva.app/privacy/linguatomo.html',
                ),
                child: const Text('Privacy Policy'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                onPressed: () =>
                    _open(context, 'https://astraiva.app/terms.html'),
                child: const Text('Terms of Use'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
