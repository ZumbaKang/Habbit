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

    test('level-up grants +1 all stats and a pending bonus point', () {
      final rabbit = Rabbit.starter(id: 'r1');
      final leveled = applyXp(rabbit, xpToNextLevel(1));
      expect(leveled.level, 2);
      expect(leveled.stats.power, rabbit.stats.power + 1);
      expect(leveled.stats.speed, rabbit.stats.speed + 1);
      expect(leveled.stats.charm, rabbit.stats.charm + 1);
      expect(leveled.stats.luck, rabbit.stats.luck + 1);
      expect(leveled.pendingStatPoints, 1);

      final boosted = assignBonusStat(leveled, StatKind.charm);
      expect(boosted.stats.charm, leveled.stats.charm + 1);
      expect(boosted.pendingStatPoints, 0);
    });
  });

  group('shop', () {
    test('buys cosmetic and deducts clovers', () {
      final profile = UserProfile(uid: 'u', clovers: 30, createdAt: DateTime(2026));
      final rabbit = Rabbit.starter(id: 'r1');
      final item = CosmeticsCatalog.byId('fur_cocoa')!;
      final result = buyCosmetic(profile: profile, rabbit: rabbit, item: item);
      expect(result.profile.clovers, 30 - item.price);
      expect(result.profile.carrots, 0);
      expect(result.rabbit.ownedCosmetics, contains('fur_cocoa'));
    });
  });

  group('adventure', () {
    test('resolves with seedable rng and spends clovers', () {
      final profile = UserProfile(uid: 'u', clovers: 20, createdAt: DateTime(2026));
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
      expect(outcome.xpReward, greaterThan(0));
      expect(outcome.profile.clovers, isNot(20));
      expect(outcome.profile.carrots, 0);
    });
  });

  group('dating', () {
    test('can produce offspring and spends clovers', () {
      final profile = UserProfile(uid: 'u', clovers: 40, createdAt: DateTime(2026));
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
      expect(outcome.profile.clovers, lessThan(40));
      expect(outcome.profile.carrots, 0);
      if (outcome.success) {
        expect(outcome.offspring, isNotNull);
        expect(outcome.offspring!.generation, 2);
      }
    });
  });

  group('pvp', () {
    test('updates rating and spends clover entry fee', () {
      final profile = UserProfile(uid: 'u', clovers: 10, arenaRating: 1000, createdAt: DateTime(2026));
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
      expect(outcome.profile.clovers == 7 || outcome.profile.clovers == 13, isTrue);
      expect(outcome.profile.carrots, 0);
    });
  });
}
