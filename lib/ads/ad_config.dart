/// ============================================================
/// AdMob-Konfiguration – HIER trägt Marcus seine echten IDs ein.
/// ============================================================
///
/// Aktuell sind ausschließlich die offiziellen Google-TEST-IDs
/// eingetragen (damit keine echten Anzeigen laufen und kein
/// AdMob-Konto riskiert wird).
///
/// Vor der Veröffentlichung ersetzen:
/// 1. [androidAppId] / [iosAppId] – AdMob-App-ID (mit "~")
///    Zusätzlich muss die Android-App-ID auch in
///    android/app/src/main/AndroidManifest.xml stehen
///    (Meta-Data "com.google.android.gms.ads.APPLICATION_ID")
///    und die iOS-App-ID in ios/Runner/Info.plist
///    (Key "GADApplicationIdentifier").
/// 2. [androidRewardedId] / [iosRewardedId] – Rewarded-Unit-ID (mit "/")
/// 3. [androidInterstitialId] / [iosInterstitialId] – Interstitial-Unit-ID
///
/// Die echten IDs bekommt man in der AdMob-Konsole unter
/// "Apps" bzw. "Anzeigenblöcke". Niemals eigene Anzeigen anklicken!
class AdConfig {
  // --- TEST-IDs von Google (vor Release ersetzen!) ---
  static const String androidAppId =
      'ca-app-pub-3940256099942544~3347511713'; // TEST
  static const String iosAppId =
      'ca-app-pub-3940256099942544~1458002511'; // TEST
  static const String androidRewardedId =
      'ca-app-pub-3940256099942544/5224354917'; // TEST
  static const String iosRewardedId =
      'ca-app-pub-3940256099942544/1712485313'; // TEST
  static const String androidInterstitialId =
      'ca-app-pub-3940256099942544/1033173712'; // TEST
  static const String iosInterstitialId =
      'ca-app-pub-3940256099942544/4411468910'; // TEST

  /// Mindestabstand zwischen zwei Interstitials.
  static const Duration interstitialCooldown = Duration(minutes: 3);
}
