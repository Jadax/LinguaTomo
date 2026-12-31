import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/local_store.dart';
import '../config/monetization_config.dart';

String _dayKey(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-'
    '${time.month.toString().padLeft(2, '0')}-'
    '${time.day.toString().padLeft(2, '0')}';

class PhotoQuotaState {
  const PhotoQuotaState({required this.dateKey, required this.used});

  final String dateKey;
  final int used;

  /// Free photo checks left on [now]'s calendar day. Plus members are
  /// unlimited and handled by callers through [membershipProvider].
  int remainingFor(DateTime now) {
    if (_dayKey(now) != dateKey) {
      return MonetizationConfig.freePhotoChecksPerDay;
    }
    final left = MonetizationConfig.freePhotoChecksPerDay - used;
    return left < 0 ? 0 : left;
  }
}

/// Daily free allowance for Snap & Grade photo checks. The core course and
/// live writing stay unlimited for everyone; only the optional camera OCR
/// feature has a gentle daily cap on the free plan.
class PhotoQuotaNotifier extends Notifier<PhotoQuotaState> {
  static const _key = 'photo_grade_quota_v1';

  @override
  PhotoQuotaState build() {
    final raw = localStore?.get(_key);
    if (raw is Map) {
      return PhotoQuotaState(
        dateKey: '${raw['date'] ?? ''}',
        used: (raw['used'] as num?)?.toInt() ?? 0,
      );
    }
    return const PhotoQuotaState(dateKey: '', used: 0);
  }

  int remaining({DateTime? now}) => state.remainingFor(now ?? DateTime.now());

  Future<void> consume({DateTime? now}) async {
    final time = now ?? DateTime.now();
    final today = _dayKey(time);
    final used = state.dateKey == today ? state.used + 1 : 1;
    state = PhotoQuotaState(dateKey: today, used: used);
    await localStore?.put(_key, {'date': today, 'used': used});
  }
}

final photoQuotaProvider =
    NotifierProvider<PhotoQuotaNotifier, PhotoQuotaState>(
      PhotoQuotaNotifier.new,
    );
