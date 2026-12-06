import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Google AdMob: the consent prompt (EU, UK and other regions that need one)
/// and SDK start-up. Ads only show on Android, and never on the home
/// countdown or the widget, only as a banner at the bottom of Settings and
/// the bucket list.
///
/// Release builds show the real "LifeMeter – Bottom banner" unit. Debug
/// and profile builds show Google's test unit, so tapping ads while
/// developing never counts as invalid traffic. Ad unit IDs are not secret.
abstract final class Ads {
  static const _banner = 'ca-app-pub-3002721976030617/9445565898';
  static const _testBanner = 'ca-app-pub-3940256099942544/9214589741';

  /// The banner unit to request, or null where this build shows no ads.
  static String? get bannerUnitId {
    if (!_supported) return null;
    return kReleaseMode ? _banner : _testBanner;
  }

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// True once consent allows ads and the SDK has started.
  static final ready = ValueNotifier<bool>(false);

  /// True when the user must be able to change their consent later
  /// (Settings then shows "Privacy choices").
  static final privacyChoicesRequired = ValueNotifier<bool>(false);

  static bool _started = false;

  /// Asks for consent where the law requires it, then starts the SDK.
  /// Called once at launch and not awaited, so it never delays the app.
  static Future<void> start() async {
    if (_started || bannerUnitId == null) return;
    _started = true;

    // Consent given in an earlier session lets ads load straight away
    // while the consent status refreshes in the background.
    if (await ConsentInformation.instance.canRequestAds()) {
      await _startSdk();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) async {
          await _refreshPrivacyChoices();
          if (await ConsentInformation.instance.canRequestAds()) {
            await _startSdk();
          }
        });
      },
      // Offline or misconfigured: try again next launch. The app works
      // the same without ads.
      (_) {},
    );
  }

  /// Opens Google's form to change or withdraw ad consent.
  static Future<void> showPrivacyChoices() async {
    await ConsentForm.showPrivacyOptionsForm((_) async {
      await _refreshPrivacyChoices();
      ready.value = await ConsentInformation.instance.canRequestAds();
    });
  }

  static Future<void> _refreshPrivacyChoices() async {
    privacyChoicesRequired.value =
        await ConsentInformation.instance
            .getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
  }

  static Future<void> _startSdk() async {
    if (ready.value) return;
    await MobileAds.instance.initialize();
    ready.value = true;
  }
}
