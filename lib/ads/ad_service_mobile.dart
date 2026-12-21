import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

/// Echte AdMob-Implementierung für Android/iOS.
/// - UMP-Consent (EU/DSGVO) vor der Initialisierung
/// - Rewarded Ads als Hauptformat
/// - Interstitials nur sparsam mit Cooldown, an natürlichen Pausen
class AdService {
  static final AdService instance = AdService._();
  AdService._();

  bool get adsSupported => Platform.isAndroid || Platform.isIOS;
  bool get isDemoMode => false;

  RewardedAd? _rewarded;
  InterstitialAd? _interstitial;
  DateTime? _lastInterstitialAt;
  bool _initialized = false;

  String get _rewardedId =>
      Platform.isIOS ? AdConfig.iosRewardedId : AdConfig.androidRewardedId;
  String get _interstitialId => Platform.isIOS
      ? AdConfig.iosInterstitialId
      : AdConfig.androidInterstitialId;

  Future<void> init() async {
    if (!adsSupported || _initialized) return;
    _initialized = true;
    // 1) UMP-Consent: In der EU ist ein zertifiziertes
    //    Einwilligungsformular Pflicht, bevor personalisierte
    //    Werbung geladen werden darf.
    final params = ConsentRequestParameters();
    final completer = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
          if (formError != null) {
            debugPrint('UMP consent form error: ${formError.message}');
          }
          if (!completer.isCompleted) completer.complete();
        });
      },
      (error) {
        debugPrint('UMP consent update error: ${error.message}');
        if (!completer.isCompleted) completer.complete();
      },
    );
    await completer.future;
    // 2) AdMob starten und erste Ads vorladen.
    await MobileAds.instance.initialize();
    _loadRewarded();
    _loadInterstitial();
  }

  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewarded = ad,
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded failed to load: $error');
          _rewarded = null;
        },
      ),
    );
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _interstitial = null;
        },
      ),
    );
  }

  /// Zeigt eine Rewarded Ad. true = Nutzer hat sie zu Ende
  /// geschaut und bekommt die Belohnung.
  Future<bool> showRewarded() async {
    if (!adsSupported) return false;
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      return false;
    }
    _rewarded = null;
    final completer = Completer<bool>();
    var rewarded = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadRewarded();
        if (!completer.isCompleted) completer.complete(rewarded);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _loadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
    );
    await ad.show(onUserEarnedReward: (_, _ ) => rewarded = true);
    return completer.future;
  }

  /// Interstitial nur an natürlichen Pausen (z. B. nach dem
  /// Schließen des Shops) und höchstens alle paar Minuten.
  Future<void> maybeShowInterstitial() async {
    if (!adsSupported) return;
    final now = DateTime.now();
    if (_lastInterstitialAt != null &&
        now.difference(_lastInterstitialAt!) < AdConfig.interstitialCooldown) {
      return;
    }
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _interstitial = null;
    _lastInterstitialAt = now;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _loadInterstitial();
      },
    );
    await ad.show();
  }
}
