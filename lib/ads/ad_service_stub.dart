/// Web-/Desktop-Version: Werbung ist deaktiviert.
/// Rewarded-Aktionen gelten als "Demo" und gewähren die Belohnung,
/// damit Marcus den Spielfluss im Browser-Prototyp testen kann.
class AdService {
  static final AdService instance = AdService._();
  AdService._();

  bool get adsSupported => false;
  bool get isDemoMode => true;

  Future<void> init() async {}

  /// true = Belohnung gewähren.
  Future<bool> showRewarded() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return true;
  }

  Future<void> maybeShowInterstitial() async {}
}
