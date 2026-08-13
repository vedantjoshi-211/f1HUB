import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService instance = AdService._internal();
  AdService._internal();

  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoading = false;
  DateTime? _lastInterstitialShown;

  /// Minimum gap between interstitial ads (2 minutes)
  static const _interstitialCooldown = Duration(minutes: 2);

  /// Returns true if enough time has passed since the last interstitial
  bool get canShowInterstitial {
    if (_lastInterstitialShown == null) return true;
    return DateTime.now().difference(_lastInterstitialShown!) >= _interstitialCooldown;
  }

  /// Test IDs — replace with real production IDs before release!
  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/1033173712';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/4411468910';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  /// Preloads an interstitial silently in background so it's ready when needed.
  void preloadInterstitialAd() {
    if (_isInterstitialAdLoading || _interstitialAd != null) return;
    loadInterstitialAd(onAdLoaded: () {}, onAdFailedToLoad: () {});
  }

  /// Loads an Interstitial Ad.
  void loadInterstitialAd({required VoidCallback onAdLoaded, required VoidCallback onAdFailedToLoad}) {
    if (_isInterstitialAdLoading || _interstitialAd != null) {
      if (_interstitialAd != null) onAdLoaded();
      return;
    }
    _isInterstitialAdLoading = true;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('InterstitialAd loaded.');
          _interstitialAd = ad;
          _isInterstitialAdLoading = false;
          onAdLoaded();
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('InterstitialAd failed to load: $error');
          _interstitialAd = null;
          _isInterstitialAdLoading = false;
          onAdFailedToLoad();
        },
      ),
    );
  }

  /// Shows the loaded interstitial if cooldown has passed.
  /// Calls [onAdDismissed] immediately if ad not ready or cooldown active.
  void showInterstitialAd({required VoidCallback onAdDismissed}) {
    if (_interstitialAd == null || !canShowInterstitial) {
      debugPrint('Interstitial skipped: ${_interstitialAd == null ? "not loaded" : "cooldown active"}');
      onAdDismissed();
      return;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _lastInterstitialShown = DateTime.now();
        debugPrint('InterstitialAd showed fullscreen content.');
      },
      onAdDismissedFullScreenContent: (ad) {
        debugPrint('InterstitialAd dismissed.');
        ad.dispose();
        _interstitialAd = null;
        // Preload next one right after dismiss
        preloadInterstitialAd();
        onAdDismissed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('InterstitialAd failed to show: $error');
        ad.dispose();
        _interstitialAd = null;
        onAdDismissed();
      },
    );

    _interstitialAd!.show();
    _interstitialAd = null;
  }
}
