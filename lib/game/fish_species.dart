import 'package:material_ui/material_ui.dart';

class FishSpecies {
  final String id;
  final Color body;
  final Color fin;
  final Color accent;
  final double baseCost;
  final double incomePerSecond;
  const FishSpecies({
    required this.id,
    required this.body,
    required this.fin,
    required this.accent,
    required this.baseCost,
    required this.incomePerSecond,
  });

  /// Preis steigt mit jedem weiteren Fisch derselben Art.
  double costFor(int owned) =>
      baseCost * (1 + owned * 0.55) * (owned >= 10 ? 1.6 : 1.0);
}

const List<FishSpecies> kSpecies = [
  FishSpecies(
    id: 'ruby',
    body: Color(0xFFD7263D),
    fin: Color(0xFFF4606C),
    accent: Color(0xFFFFC2C9),
    baseCost: 25,
    incomePerSecond: 0.6,
  ),
  FishSpecies(
    id: 'sapphire',
    body: Color(0xFF1D6FD1),
    fin: Color(0xFF4FA8E8),
    accent: Color(0xFFBFE3FF),
    baseCost: 140,
    incomePerSecond: 2.6,
  ),
  FishSpecies(
    id: 'violet',
    body: Color(0xFF7B2CBF),
    fin: Color(0xFFC77DFF),
    accent: Color(0xFFFFB3E2),
    baseCost: 750,
    incomePerSecond: 11,
  ),
  FishSpecies(
    id: 'gold',
    body: Color(0xFFE8A317),
    fin: Color(0xFFFFC94D),
    accent: Color(0xFFFFF0C2),
    baseCost: 4200,
    incomePerSecond: 48,
  ),
  FishSpecies(
    id: 'galaxy',
    body: Color(0xFF123B7A),
    fin: Color(0xFF2EC4B6),
    accent: Color(0xFFE0AAFF),
    baseCost: 26000,
    incomePerSecond: 220,
  ),
];

class DecorItem {
  final String id;
  final double cost;
  final double incomeBonus; // z. B. 0.10 = +10 %
  const DecorItem(this.id, this.cost, this.incomeBonus);
}

const List<DecorItem> kDecor = [
  DecorItem('plants', 300, 0.10),
  DecorItem('castle', 1800, 0.15),
  DecorItem('coral', 9000, 0.20),
  DecorItem('treasure', 45000, 0.30),
];
