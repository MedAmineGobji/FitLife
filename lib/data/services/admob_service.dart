import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/config/ad_config.dart';
import 'ad_service.dart';

/// Publicités Google, avec les identifiants de test de [AdConfig].
class AdMobService implements AdService {
  /// Google périme une annonce plein écran une heure après son chargement.
  static const _lifetime = Duration(minutes: 55);

  // Annonces non personnalisées : aucune donnée de sport ou de santé n'est
  // transmise, et l'application n'a pas à suivre l'utilisateur.
  static const _request = AdRequest(nonPersonalizedAds: true);

  Future<void>? _started;
  InterstitialAd? _interstitial;
  DateTime? _loadedAt;
  bool _loading = false;

  /// Démarre le SDK à la première annonce, pour ne pas ralentir le lancement.
  Future<void> _start() => _started ??= () async {
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.g),
    );
    await MobileAds.instance.initialize();
  }();

  @override
  Future<LoadedBanner?> loadBanner(int width) async {
    try {
      await _start();
      final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
      if (size == null) return null;
      final loaded = Completer<LoadedBanner?>();
      final banner = BannerAd(
        adUnitId: AdConfig.banner,
        size: size,
        request: _request,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (loaded.isCompleted) return;
            loaded.complete(
              LoadedBanner(
                child: AdWidget(ad: ad as BannerAd),
                size: Size(size.width.toDouble(), size.height.toDouble()),
                dispose: ad.dispose,
              ),
            );
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('Bannière non chargée : ${error.message}');
            ad.dispose();
            if (!loaded.isCompleted) loaded.complete(null);
          },
        ),
      );
      await banner.load();
      return await loaded.future;
    } catch (error) {
      debugPrint('Bannière indisponible : $error');
      return null;
    }
  }

  bool get _isReady =>
      _interstitial != null && clock.now().difference(_loadedAt!) < _lifetime;

  @override
  Future<void> prepareInterstitial() async {
    if (_loading || _isReady) return;
    _loading = true;
    _interstitial?.dispose();
    _interstitial = null;
    try {
      await _start();
      await InterstitialAd.load(
        adUnitId: AdConfig.interstitial,
        request: _request,
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitial = ad;
            _loadedAt = clock.now();
            _loading = false;
          },
          onAdFailedToLoad: (error) {
            debugPrint('Interstitielle non chargée : ${error.message}');
            _loading = false;
          },
        ),
      );
    } catch (error) {
      debugPrint('Interstitielle indisponible : $error');
      _loading = false;
    }
  }

  @override
  Future<bool> showInterstitial() async {
    if (!_isReady) return false;
    final ad = _interstitial!;
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) => ad.dispose(),
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Interstitielle non affichée : ${error.message}');
        ad.dispose();
      },
    );
    try {
      await ad.show();
      return true;
    } catch (error) {
      debugPrint('Interstitielle non affichée : $error');
      return false;
    }
  }
}
