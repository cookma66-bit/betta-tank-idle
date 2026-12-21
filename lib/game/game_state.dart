import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fish_species.dart';

class Quest {
  final String id;
  final int target;
  final double reward;
  const Quest(this.id, this.target, this.reward);
}

const List<Quest> kQuests = [
  Quest('feed', 10, 150),
  Quest('fish', 6, 400),
  Quest('coins', 2500, 800),
  Quest('tank', 3, 2000),
];

class GameState extends ChangeNotifier {
  static const _prefsKey = 'betta_tank_idle_v1';

  double coins = 40;
  Map<String, int> fishCounts = {'ruby': 1};
  int tankLevel = 1;
  Set<String> decorOwned = {};
  int feedCount = 0;
  double totalEarned = 0;
  Set<String> questsClaimed = {};
  String? lastDailyClaim; // yyyy-mm-dd
  int dailyStreak = 0;
  String? languageOverride; // 'de' | 'en' | null = System
  DateTime? _boostUntil;
  DateTime? _lastFeedAt;
  double pendingOfflineCoins = 0;

  Timer? _ticker;
  DateTime _lastTick = DateTime.now();
  int _saveCounter = 0;

  int get totalFish => fishCounts.values.fold(0, (a, b) => a + b);
  bool get boostActive =>
      _boostUntil != null && DateTime.now().isBefore(_boostUntil!);
  Duration get boostRemaining =>
      boostActive ? _boostUntil!.difference(DateTime.now()) : Duration.zero;

  double get tankMultiplier => 1 + (tankLevel - 1) * 0.25;
  double get decorMultiplier =>
      1 +
      kDecor
          .where((d) => decorOwned.contains(d.id))
          .fold(0.0, (a, d) => a + d.incomeBonus);

  double get incomePerSecond {
    var base = 0.0;
    for (final s in kSpecies) {
      base += (fishCounts[s.id] ?? 0) * s.incomePerSecond;
    }
    return base * tankMultiplier * decorMultiplier * (boostActive ? 2.0 : 1.0);
  }

  double tankUpgradeCost() =>
      tankLevel >= 10
          ? double.infinity
          : (200 * math.pow(3.2, tankLevel - 1)).toDouble();

  bool get feedReady =>
      _lastFeedAt == null ||
      DateTime.now().difference(_lastFeedAt!) >= const Duration(seconds: 6);
  double get feedCooldownFraction {
    if (_lastFeedAt == null) return 1;
    final elapsed = DateTime.now().difference(_lastFeedAt!).inMilliseconds;
    return (elapsed / 6000).clamp(0.0, 1.0);
  }

  String get _today {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  bool get dailyAvailable => lastDailyClaim != _today;
  double get dailyReward => 120 * (1 + math.min(dailyStreak, 6) * 0.5);

  int questProgress(Quest q) => switch (q.id) {
    'feed' => feedCount,
    'fish' => totalFish,
    'coins' => totalEarned.floor(),
    'tank' => tankLevel,
    _ => 0,
  };

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        coins = (m['coins'] as num?)?.toDouble() ?? coins;
        fishCounts = (m['fish'] as Map<String, dynamic>? ?? {'ruby': 1}).map(
          (k, v) => MapEntry(k, (v as num).toInt()),
        );
        tankLevel = m['tank'] as int? ?? 1;
        decorOwned = ((m['decor'] as List?) ?? []).cast<String>().toSet();
        feedCount = m['feedCount'] as int? ?? 0;
        totalEarned = (m['totalEarned'] as num?)?.toDouble() ?? 0;
        questsClaimed = ((m['quests'] as List?) ?? []).cast<String>().toSet();
        lastDailyClaim = m['lastDaily'] as String?;
        dailyStreak = m['streak'] as int? ?? 0;
        languageOverride = m['lang'] as String?;
        final lastSeen = m['lastSeen'] as int?;
        if (lastSeen != null) {
          final awaySeconds =
              (DateTime.now().millisecondsSinceEpoch - lastSeen) / 1000;
          // Offline-Einkommen: max. 8 Stunden, 50 % Rate.
          final capped = math.min(awaySeconds, 8 * 3600);
          if (capped > 120) {
            pendingOfflineCoins = incomePerSecond * capped * 0.5;
          }
        }
      } catch (_) {
        // Beschädigte Daten: mit Standardwerten weiter.
      }
    }
    _lastTick = DateTime.now();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final now = DateTime.now();
      final dt = now.difference(_lastTick).inMilliseconds / 1000.0;
      _lastTick = now;
      final gain = incomePerSecond * dt;
      coins += gain;
      totalEarned += gain;
      if (++_saveCounter % 40 == 0) save();
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode({
        'coins': coins,
        'fish': fishCounts,
        'tank': tankLevel,
        'decor': decorOwned.toList(),
        'feedCount': feedCount,
        'totalEarned': totalEarned,
        'quests': questsClaimed.toList(),
        'lastDaily': lastDailyClaim,
        'streak': dailyStreak,
        'lang': languageOverride,
        'lastSeen': DateTime.now().millisecondsSinceEpoch,
      }),
    );
  }

  /// Füttern: sofortiger Münz-Bonus + kurze Glücksphase.
  /// Gibt den Bonus zurück, 0 wenn Cooldown aktiv.
  double feed() {
    if (!feedReady) return 0;
    _lastFeedAt = DateTime.now();
    feedCount++;
    final bonus = math.max(8.0, incomePerSecond * 20);
    coins += bonus;
    totalEarned += bonus;
    save();
    notifyListeners();
    return bonus;
  }

  void activateBoost(Duration d) {
    final base = boostActive ? _boostUntil! : DateTime.now();
    _boostUntil = base.add(d);
    notifyListeners();
  }

  bool buyFish(FishSpecies s) {
    final owned = fishCounts[s.id] ?? 0;
    final cost = s.costFor(owned);
    if (coins < cost) return false;
    coins -= cost;
    fishCounts[s.id] = owned + 1;
    save();
    notifyListeners();
    return true;
  }

  bool buyTankUpgrade() {
    final cost = tankUpgradeCost();
    if (coins < cost || tankLevel >= 10) return false;
    coins -= cost;
    tankLevel++;
    save();
    notifyListeners();
    return true;
  }

  bool buyDecor(DecorItem d) {
    if (decorOwned.contains(d.id) || coins < d.cost) return false;
    coins -= d.cost;
    decorOwned.add(d.id);
    save();
    notifyListeners();
    return true;
  }

  double claimDaily() {
    if (!dailyAvailable) return 0;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yStr =
        '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    dailyStreak = (lastDailyClaim == yStr) ? dailyStreak + 1 : 1;
    lastDailyClaim = _today;
    final reward = dailyReward;
    coins += reward;
    totalEarned += reward;
    save();
    notifyListeners();
    return reward;
  }

  bool claimQuest(Quest q) {
    if (questsClaimed.contains(q.id) || questProgress(q) < q.target) {
      return false;
    }
    questsClaimed.add(q.id);
    coins += q.reward;
    totalEarned += q.reward;
    save();
    notifyListeners();
    return true;
  }

  void claimOffline({bool doubled = false}) {
    final amount = pendingOfflineCoins * (doubled ? 2 : 1);
    coins += amount;
    totalEarned += amount;
    pendingOfflineCoins = 0;
    save();
    notifyListeners();
  }

  void setLanguage(String? lang) {
    languageOverride = lang;
    save();
    notifyListeners();
  }

  Future<void> resetAll() async {
    coins = 40;
    fishCounts = {'ruby': 1};
    tankLevel = 1;
    decorOwned = {};
    feedCount = 0;
    totalEarned = 0;
    questsClaimed = {};
    lastDailyClaim = null;
    dailyStreak = 0;
    pendingOfflineCoins = 0;
    _boostUntil = null;
    await save();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

String formatCoins(double v) {
  if (v < 1000) return v.floor().toString();
  if (v < 1000000) return '${(v / 1000).toStringAsFixed(1)}k';
  if (v < 1000000000) return '${(v / 1000000).toStringAsFixed(2)}M';
  return '${(v / 1000000000).toStringAsFixed(2)}B';
}
