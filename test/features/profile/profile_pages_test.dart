import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixam_mart_store/common/controllers/theme_controller.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/auth/domain/services/auth_service_interface.dart';
import 'package:sixam_mart_store/features/language/domain/models/language_model.dart';
import 'package:sixam_mart_store/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_store/features/language/domain/services/language_service_interface.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' hide Module;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/profile/screens/profile_screen.dart';
import 'package:sixam_mart_store/features/profile/screens/update_profile_screen.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

class _AuthService implements AuthServiceInterface {
  _AuthService(this.type);
  final String type;
  @override
  String getUserType() => type;
  @override
  bool isNotificationActive() => true;
  @override
  String getUserToken() => 'token';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _LanguageService implements LanguageServiceInterface {
  @override
  Locale getLocaleFromSharedPref() => const Locale('en', 'US');
  @override
  int setSelectedLanguageIndex(List<LanguageModel> languages, Locale locale) => 0;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  @override
  ProfileModel? get profileModel => ProfileModel(
        fName: 'Aman', lName: 'Sahani', email: 'aman@gmail.com', phone: '+919638569809', memberSinceDays: 449, orderCount: 23,
        employeeInfo: EmployeeInfo(fName: 'Staff', lName: 'Member', email: 'staff@gmail.com'),
      );
  @override
  ModulePermissionModel? get modulePermission => ModulePermissionModel(order: true);
  @override
  Future<void> getProfile() async {}
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  @override
  ConfigModel? get configModel => ConfigModel(country: 'IN', currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2);
}

void main() {
  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'), (MethodCall call) async => Directory.systemTemp.path,
    );
    final FontLoader roboto = FontLoader('Roboto');
    for (final String f in ['Regular', 'Medium', 'Bold']) {
      roboto.addFont(Future.value(ByteData.sublistView(File('assets/font/Roboto-$f.ttf').readAsBytesSync())));
    }
    await roboto.load();
    final FontLoader icons = FontLoader('MaterialIcons');
    icons.addFont(Future.value(ByteData.sublistView(File('C:/Users/Lenovo/fvm/versions/3.47.5/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync())));
    await icons.load();
  });

  Future<GlobalKey> open(WidgetTester tester, Widget screen, {String type = 'owner', bool dark = false, double width = 393, double height = 900, double scale = 1}) async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    Get.put<SplashController>(_Splash());
    Get.put<ProfileController>(_Profile());
    Get.put<AuthController>(AuthController(authServiceInterface: _AuthService(type)));
    Get.put<LocalizationController>(LocalizationController(languageServiceInterface: _LanguageService()));
    Get.put<ThemeController>(ThemeController(sharedPreferences: await SharedPreferences.getInstance()));
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: key,
      child: MediaQuery(
        data: MediaQueryData(size: Size(width, height), textScaler: TextScaler.linear(scale)),
        child: GetMaterialApp(theme: dark ? dark_theme.dark : light_theme.light, home: screen),
      ),
    ));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return key;
  }

  Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
    await tester.runAsync(() async {
      final RenderRepaintBoundary b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image img = await b.toImage(pixelRatio: 2);
      final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
      File('C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/profile_$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('profile page: name, numbers, preferences and account rows', (tester) async {
    final GlobalKey key = await open(tester, const ProfileScreen());
    expect(find.text('Aman Sahani'), findsOneWidget);
    expect(find.text('aman@gmail.com'), findsOneWidget);
    expect(find.textContaining('449'), findsOneWidget);
    expect(find.text('23'), findsOneWidget);
    for (final String row in ['dark_mode', 'system_notification', 'change_password', 'edit_profile', 'delete_account']) {
      expect(find.text(row), findsOneWidget, reason: row);
    }
    expect(find.textContaining('version'), findsOneWidget);
    await shot(tester, key, 'account');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the dark mode row switches the theme', (tester) async {
    await open(tester, const ProfileScreen());
    final ThemeController theme = Get.find<ThemeController>();
    expect(theme.darkTheme, isFalse);
    await tester.tap(find.text('dark_mode'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(theme.darkTheme, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a staff member sees no password / edit / delete rows', (tester) async {
    await open(tester, const ProfileScreen(), type: 'employee');
    expect(find.text('Staff Member'), findsOneWidget);
    expect(find.text('change_password'), findsNothing);
    expect(find.text('delete_account'), findsNothing);
    expect(find.text('dark_mode'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('edit profile page: photo with camera, the details, locked e-mail, password row and the Update button', (tester) async {
    final GlobalKey key = await open(tester, const UpdateProfileScreen(), height: 850);
    expect(find.text('basic_information'), findsOneWidget);
    expect(find.text('email_can_not_be_edited'), findsOneWidget);
    expect(find.text('aman@gmail.com'), findsOneWidget);
    expect(find.text('update'), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt_rounded), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    await shot(tester, key, 'edit');
    await tester.pumpWidget(const SizedBox());
  });

  for (final double width in [320, 393, 800]) {
    for (final bool dark in [false, true]) {
      testWidgets('both pages fit at $width (dark: $dark, big text)', (tester) async {
        await open(tester, const ProfileScreen(), width: width, dark: dark, scale: 1.4, height: 1400);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
            await open(tester, const UpdateProfileScreen(), width: width, dark: dark, scale: 1.4, height: 1400);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
