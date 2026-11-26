import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/bottom_nav_item_widget.dart';
import 'package:sixam_mart_store/features/home/screens/home_screen.dart';
import 'package:sixam_mart_store/features/home/widgets/ads_section_widget.dart';
import 'package:sixam_mart_store/features/home/widgets/business_analytics_widget.dart';
import 'package:sixam_mart_store/features/home/widgets/home_app_bar_widget.dart';
import 'package:sixam_mart_store/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_store/features/notification/domain/models/notification_model.dart';
import 'package:sixam_mart_store/features/notification/domain/services/notification_service_interface.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart';
import 'package:sixam_mart_store/theme/light_theme.dart';
import 'package:sixam_mart_store/util/images.dart';

class _FakeProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeNotificationService implements NotificationServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileController extends ProfileController {
  _FakeProfileController(this._model) : super(profileServiceInterface: _FakeProfileService());
  final ProfileModel _model;
  @override
  ProfileModel? get profileModel => _model;
}

class _FakeSplashController extends SplashController {
  _FakeSplashController() : super(splashServiceInterface: _FakeSplashService());
  @override
  ConfigModel? get configModel => ConfigModel(currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2);
}

class _FakeNotificationController extends NotificationController {
  _FakeNotificationController() : super(notificationServiceInterface: _FakeNotificationService());
  @override
  bool get hasNotification => true;
  @override
  List<NotificationModel>? get notificationList => List.generate(250, (_) => NotificationModel());
  @override
  int? getSeenNotificationCount() => 0;
}

/// Small phone, regular phones, tablet, laptop, wide desktop (web).
const List<Size> _sizes = [Size(320, 568), Size(360, 640), Size(411, 891), Size(768, 1024), Size(1280, 800), Size(1920, 1080)];

void main() {
  setUp(() {
    Get.reset();
    Get.put<SplashController>(_FakeSplashController());
    Get.put<NotificationController>(_FakeNotificationController());
  });

  for (final bool dark in [false, true]) {
    for (final double textScale in [1.0, 1.5]) {
      for (final Size size in _sizes) {
        testWidgets('Home pieces fit: ${size.width.toInt()}x${size.height.toInt()} dark=$dark textScale=$textScale', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          /// A huge amount on purpose: it must shrink, not overflow.
          final ProfileController profile = _FakeProfileController(ProfileModel(
            totalEarning: 98765432109.5, todaysEarning: 1.0, orderCount: 99999999,
          ));
          Get.put<ProfileController>(profile);

          await tester.pumpWidget(MaterialApp(
            theme: dark ? darkThemeForTest : lightThemeForTest,
            home: MediaQuery(
              data: MediaQueryData(size: size, textScaler: TextScaler.linear(textScale)),
              child: Scaffold(
                appBar: const HomeAppBarWidget(),
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(15),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    PermissionWarningWidget(isBatteryPermission: true, onTap: () {}, closeOnTap: () {}),
                    PermissionWarningWidget(isBatteryPermission: false, onTap: () {}, closeOnTap: () {}),
                    BusinessAnalyticsWidget(profileController: profile),
                    const SizedBox(height: 20),
                    const AdsSectionWidget(),
                    const SizedBox(height: 15),
                    const BogoOfferCard(),
                    const SizedBox(height: 15),
                    const EmptyOrdersWidget(status: 'Ready For Handover And Something Really Long'),
                  ]),
                ),
                bottomNavigationBar: SizedBox(
                  height: 72,
                  child: Row(children: [
                    BottomNavItemWidget(title: 'Home', selectedIcon: Images.refNavHome, unSelectedIcon: Images.refNavHome, isSelected: true, onTap: () {}),
                    BottomNavItemWidget(title: 'Orders', selectedIcon: Images.refNavOrders, unSelectedIcon: Images.refNavOrders, onTap: () {}),
                    const Expanded(child: SizedBox()),
                    BottomNavItemWidget(title: 'Wallet', selectedIcon: Images.refNavWallet, unSelectedIcon: Images.refNavWallet, onTap: () {}),
                    BottomNavItemWidget(title: 'A very long menu label', selectedIcon: Images.refNavMenu, unSelectedIcon: Images.refNavMenu, onTap: () {}),
                  ]),
                ),
              ),
            ),
          ));
          await tester.pump(const Duration(milliseconds: 200));

          // Any RenderFlex/RenderBox overflow is thrown as a test exception.
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final bool dark in [false, true]) {
    testWidgets('Status bar icons stay visible on the Home header (dark=$dark)', (tester) async {
      Get.put<ProfileController>(_FakeProfileController(ProfileModel()));
      await tester.pumpWidget(MaterialApp(
        theme: dark ? darkThemeForTest : lightThemeForTest,
        home: const Scaffold(appBar: HomeAppBarWidget(), body: SizedBox()),
      ));
      final AnnotatedRegion<SystemUiOverlayStyle> region = tester.widget(
        find.descendant(of: find.byType(AppBar), matching: find.byWidgetPredicate((w) => w is AnnotatedRegion<SystemUiOverlayStyle>)).first,
      );
      // Light header -> DARK icons (time, battery, notifications); dark header -> LIGHT icons.
      expect(region.value.statusBarIconBrightness, dark ? Brightness.light : Brightness.dark);
      expect(region.value.statusBarBrightness, dark ? Brightness.dark : Brightness.light);
      expect(region.value.statusBarColor, Colors.transparent);
    });
  }
}

ThemeData get lightThemeForTest => light;
ThemeData get darkThemeForTest => dark;
