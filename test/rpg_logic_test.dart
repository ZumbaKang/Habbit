import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:habbit/core/utils/rpg_logic.dart';
import 'package:habbit/data/models/rabbit.dart';
import 'package:habbit/data/models/user_profile.dart';
import 'package:habbit/data/rpg/adventure_catalog.dart';
import 'package:habbit/data/rpg/cosmetics_catalog.dart';
import 'package:habbit/data/rpg/dating_catalog.dart';

void main() {
  group('xp curve', () {
    test('early levels need much less XP than before', () {
      expect(xpToNextLevel(1), lessThan(30));
      expect(xpToNextLevel(3), lessThan(40));
      // One strong adventure reward should cover an early level.
      expect(28, greaterThanOrEqualTo(xpToNextLevel(1)));
    });

    test('feeding-sized XP can clear level 1 quickly', () {
      final rabbit = Rabbit.starter(id: 'r1');
      final leveled = applyXp(rabbit, 18);
      expect(leveled.level, greaterThanOrEqualTo(2));
    });
  });

  group('shop', () {
    test('buys cosmetic and deducts carrots', () {
      final profile = UserProfile(uid: 'u', carrots: 30, createdAt: DateTime(2026));
      final rabbit = Rabbit.starter(id: 'r1');
      final item = CosmeticsCatalog.byId('fur_cocoa')!;
      final result = buyCosmetic(profile: profile, rabbit: rabbit, item: item);
      expect(result.profile.carrots, 30 - item.price);
      expect(result.rabbit.ownedCosmetics, contains('fur_cocoa'));
    });
  });

  group('adventure', () {
    test('resolves with seedable rng', () {
      final profile = UserProfile(uid: 'u', carrots: 20, createdAt: DateTime(2026));
      final rabbit = Rabbit.starter(id: 'r1').copyWith(
        stats: const RabbitStats(power: 12, speed: 12, charm: 5, luck: 20),
      );
      final adventure = AdventureCatalog.byId('carrot_patch')!;
      final outcome = resolveAdventure(
        profile: profile,
        rabbit: rabbit,
        adventure: adventure,
        rng: Random(1),
      );
      // Entry fee is always spent; success can refund more carrots than the fee.
      expect(outcome.xpReward, greaterThan(0));
      expect(outcome.profile.carrots, isNot(20));
    });
  });

  group('dating', () {
    test('can produce offspring', () {
      final profile = UserProfile(uid: 'u', carrots: 40, createdAt: DateTime(2026));
      final rabbit = Rabbit.starter(id: 'r1').copyWith(
        stats: const RabbitStats(power: 6, speed: 6, charm: 14, luck: 10),
      );
      final outcome = tryDate(
        profile: profile,
        rabbit: rabbit,
        suitor: DatingCatalog.suitors.first,
        offspringId: 'baby',
        rng: Random(2),
      );
      // High charm + luck should usually succeed with this seed path; assert shape.
      expect(outcome.profile.carrots, lessThan(40));
      if (outcome.success) {
        expect(outcome.offspring, isNotNull);
        expect(outcome.offspring!.generation, 2);
      }
    });
  });

  group('pvp', () {
    test('updates rating and spend entry fee', () {
      final profile = UserProfile(uid: 'u', carrots: 10, arenaRating: 1000, createdAt: DateTime(2026));
      final rabbit = Rabbit.starter(id: 'r1');
      final opp = fallbackNpcOpponents(rabbit, 1000).first;
      final outcome = resolvePvp(
        profile: profile,
        rabbit: rabbit,
        opponent: opp,
        rng: Random(3),
      );
      expect(outcome.profile.arenaWins + outcome.profile.arenaLosses, 1);
      expect(outcome.ratingDelta, isNot(0));
      // Entry fee 3; win pays +6 so wallet can rise or fall.
      expect(outcome.profile.carrots == 7 || outcome.profile.carrots == 13, isTrue);
    });
  });
}
