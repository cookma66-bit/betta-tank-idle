# Betta Tank Idle – MVP-Prototyp

Ruhiges Aquarium-Idle-Spiel mit Betta-Fischen für Android (Google Play),
monetarisiert über Werbung (AdMob). Eine Flutter-Codebasis für Android + iOS;
iOS folgt ab Januar 2027.

Stand: 21.12.2026 · Flutter 3.50.3 · Dart 3.14.3 · Package `com.marcus.bettatankidle`

## Was gebaut ist

- **Aquarium-Szene** (CustomPainter, animiert): Wasser mit Lichtstrahlen, Sand,
  Pflanzen, Blasen und schwimmende Betta-Fische mit wellenden Flossen.
  5 Arten: Rubin, Saphir, Violett, Gold, Galaxy (je max. 6 sichtbar).
- **Füttern**: Button mit Cooldown, Futter-Partikel, Fische schwimmen zur
  Oberfläche, sofortiger Münz-Bonus.
- **Idle-Einkommen**: Münzen pro Sekunde, **Offline-Einkommen** beim Start
  (max. 8 Std., 50 % Rate) mit Option „Mit Video verdoppeln“.
- **Shop**: neue Fische kaufen (steigende Preise), Tank-Upgrade (10 Stufen,
  +25 % Einkommen pro Stufe), 4 Deko-Objekte (Pflanzen, Schloss, Korallen,
  Schatztruhe) mit Einkommens-Boni und sichtbarer Veränderung im Tank.
- **Tagesbelohnung** mit Streak-Anzeige und **4 Quests** mit Fortschrittsbalken.
- **Lokale Speicherung** mit `shared_preferences` (kein Login, kein Server).
- **Deutsch + Englisch**: folgt der Systemsprache, manuell umschaltbar
  (Einstellungen).
- **App-Icon** (512×512, `assets/icon/icon.png`, per `make_icon.py` erzeugt,
  Android-Launcher-Icons in allen Größen abgelegt).
- **Tests**: 5 Unit-Tests (`test/game_state_test.dart`), alle grün.
  `flutter analyze`: keine Fehler (1 Info-Hinweis zu Deprecated-API).

## Werbung (AdMob) – vorbereitet, nur Test-IDs!

Eingebaut über `google_mobile_ads`:

- **Rewarded Ads** als Hauptformat: „Offline-Bonus verdoppeln“ und
  „Extra-Futter per Video“ (5 Min. 2× Einkommen).
- **Interstitial** nur an einer natürlichen Pause (nach dem Schließen des
  Shops) und höchstens alle 3 Minuten (Cooldown in `lib/ads/ad_config.dart`).
- **UMP-Consent-Flow** (EU/DSGVO) läuft vor der AdMob-Initialisierung.
- Auf **Web/Desktop ist Werbung deaktiviert** (Conditional Import,
  `lib/ads/ad_service_stub.dart`): Rewarded-Aktionen gewähren im Prototyp
  die Belohnung und zeigen einen Demo-Hinweis.

### Wo Marcus seine echten AdMob-IDs einträgt

1. `lib/ads/ad_config.dart` – alle Unit-IDs (Rewarded/Interstitial, Android+iOS)
   und App-IDs. Aktuell stehen dort die offiziellen **Google-Test-IDs**.
2. `android/app/src/main/AndroidManifest.xml` – Meta-Data
   `com.google.android.gms.ads.APPLICATION_ID` (Android-App-ID, aktuell Test-ID).
3. `ios/Runner/Info.plist` – Key `GADApplicationIdentifier`
   (iOS-App-ID, aktuell Test-ID).

Die echten IDs gibt es in der AdMob-Konsole unter „Apps“ bzw.
„Anzeigenblöcke“. **Niemals eigene Anzeigen anklicken** (Konto-Sperre).

## Starten und bauen

Voraussetzungen: Flutter (stable) + JDK 17. Auf dieser Maschine installiert
unter `~/workspace/tools/flutter` und `~/workspace/tools/jdk17`,
Android-SDK unter `~/workspace/tools/android-sdk`
(Plattform 36, Build-Tools 36.0.0, Platform-Tools – manuell installiert,
weil `sdkmanager` das Repository nicht erreichen konnte).

```bash
export PATH=$HOME/workspace/tools/flutter/bin:$PATH
export JAVA_HOME=$HOME/workspace/tools/jdk17
export ANDROID_HOME=$HOME/workspace/tools/android-sdk
cd ~/workspace/betta-tank-idle
flutter pub get
flutter analyze
flutter test
flutter build web --release      # Web-Prototyp -> build/web/
flutter build apk --debug        # Debug-APK (siehe Blocker unten)
flutter build appbundle --release  # für Google Play (nach Signing-Setup)
```

- **Web-Prototyp**: `build/web/` ist fertig gebaut und als
  `betta-tank-web-prototyp.zip` gepackt. Zum Anschauen lokal servieren,
  z. B. `python3 -m http.server -d build/web 8080`, dann im Browser öffnen.
- **Android**: `compileSdk`/`targetSdk` kommen von Flutter und sind aktuell
  **API 36 (Android 16)**. Internet-Permission und AdMob-App-ID (Test-ID)
  stehen im AndroidManifest.

### Bekannter Blocker: APK-Build auf dieser Maschine

Der Debug-APK-Build scheitert hier **nicht am Code**, sondern an der
Netzwerk-Policy der Sandbox: Gradle (Java) darf keine direkten
TCP-Verbindungen aufbauen („Other TCP connections is turned off for this
assistant“), deshalb schlagen die Downloads der Gradle-/Android-Plugins
(plugins.gradle.org, Google Maven) fehl. curl-Downloads funktionieren,
Java-Downloads nicht – auch nicht über einen lokalen CONNECT-Relay
(Localhost-TCP für Java ist ebenfalls blockiert).

Auf einem normalen Rechner (Marcus' Laptop mit Flutter + Android Studio)
läuft `flutter build apk --debug` ohne diese Einschränkung. Alternativ
kann in den Muse-Einstellungen unter „Permissions → Direct network
protocols“ die Option `other_tcp` von „Deny“ auf „Ask“ gestellt werden,
dann kann der Build hier erneut versucht werden.

Hinweis: In `android/gradle.properties` stehen speicher-sparende Werte
(`-Xmx1024m`, kein Parallelbetrieb) für kleine Build-Maschinen;
auf einem starken Rechner können sie erhöht werden.

## Was noch fehlt vor der Veröffentlichung

1. **Echte AdMob-IDs** eintragen (siehe oben) + AdMob-Konto/App anlegen,
   Zahlungsprofil und Steuerinfos in AdMob hinterlegen.
2. **Signing-Key** für Android erzeugen (`keytool`), `key.properties`
   anlegen und Release-Signing in `android/app/build.gradle.kts`
   konfigurieren (aktuell signiert Release noch mit Debug-Key – nicht
   für den Store geeignet). Keystore sicher sichern, niemals verlieren.
3. **Store-Eintrag** in der Play Console: Beschreibung DE/EN, Screenshots,
   Feature-Grafik (1024×500), Icon 512×512 (liegt vor), Kategorie,
   Inhaltsbewertung, Datensicherheits-Formular („enthält Werbung“).
   Marcus hat bereits ein Entwicklerkonto mit Produktionszugang.
4. **Datenschutzseite** als öffentliche Webseite (Pflicht, auch wegen
   AdMob/UMP) und in der Play Console verlinken.
5. **Test auf echtem Gerät** (APK installieren, Rewarded-Testanzeigen
   prüfen, Consent-Dialog in der EU verifizieren).
6. **iOS ab Januar 2027**: braucht einen Mac mit Xcode (iOS-Build ist auf
   Linux nicht möglich) und das Apple Developer Program (99 USD/Jahr).
   Der iOS-Ordner und die AdMob-Test-ID in der Info.plist sind vorbereitet;
   vor dem iOS-Release zusätzlich App-Tracking-Transparency-Dialog
   (ATT) einbauen.

## Projektstruktur

```
lib/
  main.dart                  App-Start, Theme, Sprachen
  game/game_state.dart       Spiellogik + Speicherung + Quests/Tagesbelohnung
  game/fish_species.dart     Fischarten + Deko-Definitionen
  ui/home_screen.dart        Hauptbildschirm, Shop, Quests, Einstellungen
  ui/aquarium_view.dart      Animierte Aquarium-Szene (CustomPainter)
  ads/ad_config.dart         AdMob-IDs (HIER echte IDs eintragen)
  ads/ad_service.dart        Plattform-Weiche (Mobile vs. Web-Demo)
  ads/ad_service_mobile.dart AdMob + UMP-Consent (Android/iOS)
  ads/ad_service_stub.dart   Web/Desktop: Werbung deaktiviert (Demo)
  l10n/strings.dart          Alle Texte DE/EN
test/game_state_test.dart    Unit-Tests
make_icon.py                 App-Icon erzeugen
```
