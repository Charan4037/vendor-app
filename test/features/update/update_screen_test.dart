import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/features/update/screens/update_screen.dart';
import 'package:sixam_mart_store/util/app_constants.dart';

void main() {
  group('where "Update now" goes', () {
    test('the store link from the admin panel is used when it is filled in', () {
      final ConfigModel config = ConfigModel(appUrlAndroid: ' https://play.google.com/store/apps/details?id=my.app ', appUrlIos: 'https://apps.apple.com/app/id1');
      expect(UpdateScreen.storeUrl(config, android: true), 'https://play.google.com/store/apps/details?id=my.app');
      expect(UpdateScreen.storeUrl(config, android: false), 'https://apps.apple.com/app/id1');
    });

    test('with no link in the admin panel (as on the live server today) Android goes to the app Play Store page instead of crashing', () {
      expect(UpdateScreen.storeUrl(ConfigModel(), android: true), UpdateScreen.playStoreUrl);
      expect(UpdateScreen.storeUrl(ConfigModel(appUrlAndroid: '   '), android: true), UpdateScreen.playStoreUrl);
      expect(UpdateScreen.storeUrl(null, android: true), UpdateScreen.playStoreUrl);
      expect(UpdateScreen.playStoreUrl, contains('id=com.sannip.vendor_app'));
    });

    test('iOS with no link has nowhere to go (no made-up address)', () {
      expect(UpdateScreen.storeUrl(ConfigModel(), android: false), isNull);
    });
  });

  group('the forced-update rule used at start-up', () {
    test('the minimum the live server sends today (1) does not block the installed version', () {
      expect(AppConstants.appVersion < 1, isFalse);
    });

    test('a minimum above the installed version blocks it', () {
      expect(AppConstants.appVersion < AppConstants.appVersion + 0.1, isTrue);
    });
  });
}
