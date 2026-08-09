import 'package:flutter_test/flutter_test.dart';
import 'package:linguatomo/data/achievement_data.dart';
import 'package:linguatomo/data/festival_calendar_data.dart';

void main() {
  test('achievement catalogue is large, unique and reward-backed', () {
    expect(achievements.length, greaterThanOrEqualTo(55));
    expect(
      achievements.map((item) => item.id).toSet().length,
      achievements.length,
    );
    expect(achievements.every((item) => item.reward.trim().isNotEmpty), isTrue);
    expect(
      achievements.where((item) => item.secret).length,
      greaterThanOrEqualTo(6),
    );
    expect(
      achievements.map((item) => item.rewardType).toSet(),
      containsAll(AchievementRewardType.values),
    );
    // The trophy shelf needs a meaningful set of milestones to display.
    expect(
      achievements
          .where((item) => item.rewardType == AchievementRewardType.trophy)
          .length,
      greaterThanOrEqualTo(7),
    );
    // Festival engagement must be able to grow through the whole year.
    expect(
      achievements.any((item) => item.id == 'four_seasons'),
      isTrue,
    );
    // Word achievements must exist.
    expect(
      achievements.any((item) => item.id == 'first_word'),
      isTrue,
    );
    expect(
      achievements.any((item) => item.id == 'five_hundred_words'),
      isTrue,
    );
  });

  test('festival calendar covers the year with usable learning content', () {
    expect(festivalCalendar.length, greaterThanOrEqualTo(30));
    expect(
      festivalCalendar.map((item) => item.id).toSet().length,
      festivalCalendar.length,
    );
    for (var month = 1; month <= 12; month++) {
      expect(
        festivalCalendar.any((item) => item.months.contains(month)),
        isTrue,
        reason: 'Month $month needs at least one cultural window.',
      );
    }
    expect(
      festivalCalendar.every(
        (item) => item.vocabulary.length >= 3 && item.reward.isNotEmpty,
      ),
      isTrue,
    );
  });
}
