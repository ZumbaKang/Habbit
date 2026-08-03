class AppConstants {
  static const String appName = 'Habbit';

  /// Care currency — earned from habits, spent only on feeding.
  static const int carrotsPerCompletion = 1;
  static const int feedCost = 3;
  static const int perfectDayBonus = 2;
  static const int comebackBonus = 3;

  /// Play currency — shop, dating, arena, adventures, shields.
  static const int cloversPerCompletion = 1;
  static const int perfectDayClovers = 2;
  static const int comebackClovers = 3;
  static const int streakShieldCost = 8;
  static const int arenaEntryFee = 3;
  static const int arenaWinClovers = 6;

  static const int dailyStepGoal = 10000;
  static const int feedXp = 18;
  static const int habitXp = 12;
  static const int perfectDayXp = 24;

  static const double hungerPerHour = 2.5;
  static const double happinessDecayPerHour = 1.0;
  static const double feedHungerRelief = 35;
  static const double feedHappinessBoost = 25;

  static const String prefsOnboardedKey = 'habbit_onboarded';
  static const String prefsLocalUidKey = 'habbit_local_uid';
  static const String prefsDataKey = 'habbit_local_data';
}
