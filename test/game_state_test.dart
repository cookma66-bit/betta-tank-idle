import 'package:betta_tank_idle/game/fish_species.dart';
import 'package:betta_tank_idle/game/game_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Startzustand: 1 Rubin-Betta, Einkommen > 0', () async {
    final game = GameState();
    await game.load();
    expect(game.totalFish, 1);
    expect(game.incomePerSecond, greaterThan(0));
    game.dispose();
  });

  test('Fisch kaufen zieht Münzen ab und erhöht Einkommen', () async {
    final game = GameState();
    await game.load();
    game.coins = 1000;
    final before = game.incomePerSecond;
    expect(game.buyFish(kSpecies[1]), isTrue);
    expect(game.totalFish, 2);
    expect(game.incomePerSecond, greaterThan(before));
    game.dispose();
  });

  test('Füttern gibt Bonus, Cooldown blockt zweiten Versuch', () async {
    final game = GameState();
    await game.load();
    expect(game.feed(), greaterThan(0));
    expect(game.feed(), 0);
    expect(game.feedCount, 1);
    game.dispose();
  });

  test('Tagesbelohnung nur einmal pro Tag', () async {
    final game = GameState();
    await game.load();
    expect(game.dailyAvailable, isTrue);
    expect(game.claimDaily(), greaterThan(0));
    expect(game.dailyAvailable, isFalse);
    expect(game.claimDaily(), 0);
    game.dispose();
  });

  test('formatCoins kürzt große Zahlen', () {
    expect(formatCoins(999), '999');
    expect(formatCoins(1500), '1.5k');
    expect(formatCoins(2500000), '2.50M');
  });
}
