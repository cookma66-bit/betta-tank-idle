import 'package:flutter/widgets.dart';

/// Einfache eigene Lokalisierung DE/EN (kein Codegen nötig).
class AppStrings {
  final Locale locale;
  const AppStrings(this.locale);

  bool get isDe => locale.languageCode == 'de';
  String _t(String de, String en) => isDe ? de : en;

  String get appTitle => 'Betta Tank Idle';
  String get coins => _t('Münzen', 'Coins');
  String get perSecond => _t('/Sek.', '/sec');
  String get feed => _t('Füttern', 'Feed');
  String get feedCooldown => _t('Futter lädt…', 'Food loading…');
  String get shop => _t('Shop', 'Shop');
  String get quests => _t('Quests', 'Quests');
  String get daily => _t('Tagesbelohnung', 'Daily reward');
  String get buy => _t('Kaufen', 'Buy');
  String get owned => _t('Im Tank', 'In tank');
  String get claim => _t('Abholen', 'Claim');
  String get claimed => _t('Abgeholt', 'Claimed');
  String get close => _t('Schließen', 'Close');
  String get notEnough => _t('Nicht genug Münzen', 'Not enough coins');
  String get fishSection => _t('Betta-Fische', 'Betta fish');
  String get upgradesSection => _t('Tank & Deko', 'Tank & decor');
  String get tankUpgrade => _t('Größerer Tank', 'Bigger tank');
  String tankLevel(int l) => _t('Tank-Stufe $l', 'Tank level $l');
  String tankBonus(int pct) =>
      _t('+$pct % Einkommen für alle Fische', '+$pct% income for all fish');
  String get maxLevel => _t('Maximalstufe', 'Max level');
  String get incomeEach => _t('Einkommen', 'Income');
  String get happinessActive =>
      _t('Glückliche Fische: 2× Einkommen!', 'Happy fish: 2× income!');
  String get offlineTitle => _t('Willkommen zurück!', 'Welcome back!');
  String offlineText(String amount) => _t(
    'Deine Bettas haben $amount Münzen gesammelt, während du weg warst.',
    'Your bettas collected $amount coins while you were away.',
  );
  String get doubleWithAd => _t('Mit Video verdoppeln', 'Double with video');
  String get extraFoodAd =>
      _t('Extra-Futter per Video', 'Extra food via video');
  String get extraFoodText => _t(
    'Schau ein kurzes Video und deine Fische bekommen einen Glücks-Boost (2× Einkommen für 5 Minuten).',
    'Watch a short video and your fish get a happiness boost (2× income for 5 minutes).',
  );
  String get adDemoNote => _t(
    'Demo-Modus: In der echten App läuft hier eine Rewarded Ad.',
    'Demo mode: in the real app a rewarded ad plays here.',
  );
  String get adNotReady => _t(
    'Werbung noch nicht bereit, versuch es gleich nochmal.',
    'Ad not ready yet, please try again in a moment.',
  );
  String get dailyReady =>
      _t('Deine Tagesbelohnung wartet!', 'Your daily reward is waiting!');
  String dailyStreak(int days) =>
      _t('Serie: $days Tag(e)', 'Streak: $days day(s)');
  String get dailyClaimedToday => _t(
    'Heute schon abgeholt – komm morgen wieder!',
    'Already claimed today – come back tomorrow!',
  );
  String get language => _t('Sprache', 'Language');
  String get questFeed =>
      _t('Füttere deine Fische 10-mal', 'Feed your fish 10 times');
  String get questFish =>
      _t('Besitze insgesamt 6 Fische', 'Own 6 fish in total');
  String get questCoins =>
      _t('Verdiene insgesamt 2.500 Münzen', 'Earn 2,500 coins in total');
  String get questTank => _t('Erreiche Tank-Stufe 3', 'Reach tank level 3');
  String get reward => _t('Belohnung', 'Reward');
  String get settings => _t('Einstellungen', 'Settings');
  String get privacyNote => _t(
    'Dein Fortschritt wird nur lokal auf diesem Gerät gespeichert.',
    'Your progress is stored locally on this device only.',
  );
  String get resetProgress => _t('Fortschritt zurücksetzen', 'Reset progress');
  String get resetConfirm => _t(
    'Wirklich alles zurücksetzen? Das kann nicht rückgängig gemacht werden.',
    'Really reset everything? This cannot be undone.',
  );
  String get cancel => _t('Abbrechen', 'Cancel');
  String get reset => _t('Zurücksetzen', 'Reset');
  String decorName(String id) => switch (id) {
    'plants' => _t('Wasserpflanzen', 'Aquatic plants'),
    'castle' => _t('Schloss-Ruine', 'Castle ruin'),
    'coral' => _t('Korallenriff', 'Coral reef'),
    'treasure' => _t('Schatztruhe', 'Treasure chest'),
    _ => id,
  };
  String decorDesc(String id) => switch (id) {
    'plants' => _t(
      '+10 % Einkommen, mehr Grün im Tank',
      '+10% income, more green in the tank',
    ),
    'castle' => _t(
      '+15 % Einkommen, ein Versteck für Bettas',
      '+15% income, a hideaway for bettas',
    ),
    'coral' => _t('+20 % Einkommen, Farbe pur', '+20% income, pure colour'),
    'treasure' => _t(
      '+30 % Einkommen, Glitzer inklusive',
      '+30% income, sparkle included',
    ),
    _ => '',
  };
  String speciesName(String id) => switch (id) {
    'ruby' => _t('Rubin-Betta', 'Ruby Betta'),
    'sapphire' => _t('Saphir-Betta', 'Sapphire Betta'),
    'violet' => _t('Violett-Betta', 'Violet Betta'),
    'gold' => _t('Gold-Betta', 'Golden Betta'),
    'galaxy' => _t('Galaxy-Betta', 'Galaxy Betta'),
    _ => id,
  };
  String speciesDesc(String id) => switch (id) {
    'ruby' => _t(
      'Der Klassiker in leuchtendem Rot.',
      'The classic in glowing red.',
    ),
    'sapphire' => _t('Tiefblau wie der Ozean.', 'Deep blue like the ocean.'),
    'violet' => _t(
      'Elegant in Violett und Pink.',
      'Elegant in violet and pink.',
    ),
    'gold' => _t('Selten und stolz in Gold.', 'Rare and proud in gold.'),
    'galaxy' => _t(
      'Ein Stück Nachthimmel im Tank.',
      'A piece of the night sky in your tank.',
    ),
    _ => '',
  };
}
