import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;

import 'ads/ad_service.dart';
import 'game/game_state.dart';
import 'ui/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final game = GameState();
  await game.load();
  // AdMob + UMP-Consent (auf Web/Desktop ein No-Op).
  AdService.instance.init();
  runApp(BettaTankApp(game: game));
}

class BettaTankApp extends StatelessWidget {
  final GameState game;
  const BettaTankApp({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        return MaterialApp(
          title: 'Betta Tank Idle',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2E8FB8),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          locale: game.languageOverride == null
              ? null
              : Locale(game.languageOverride!),
          supportedLocales: const [Locale('de'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: HomeScreen(game: game),
        );
      },
    );
  }
}
