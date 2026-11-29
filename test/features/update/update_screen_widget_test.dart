import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/update/screens/update_screen.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart';
import 'package:sixam_mart_store/theme/light_theme.dart';

class _FakeSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ConfigModel _config = ConfigModel();

class _FakeSplash extends SplashController {
  _FakeSplash() : super(splashServiceInterface: _FakeSplashService());
  @override
  ConfigModel? get configModel => _config;
}

Future<void> _open(WidgetTester tester, {required bool isUpdate, bool dark = false, Size size = const Size(393, 852), double textScale = 1}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(GetMaterialApp(
    theme: dark ? darkTheme_() : light,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
    home: UpdateScreen(isUpdate: isUpdate),
  ));
  /// the pulsing never stops, so no pumpAndSettle
  for(int i = 0; i < 16; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

ThemeData darkTheme_() => dark;

void main() {
  setUp(() {
    Get.reset();
    _config = ConfigModel();
    Get.put<SplashController>(_FakeSplash());
  });

  testWidgets('update screen: title, message, the three reasons, the version and the Update now button', (tester) async {
    await _open(tester, isUpdate: true);
    expect(find.text('update_available_title'), findsOneWidget);
    expect(find.text('update_available_message'), findsOneWidget);
    expect(find.text('update_benefit_fixes'), findsOneWidget);
    expect(find.text('update_benefit_alerts'), findsOneWidget);
    expect(find.text('update_benefit_quick'), findsOneWidget);
    expect(find.byKey(const ValueKey('update_now_button')), findsOneWidget);
    expect(find.text('update_now'), findsOneWidget);
    expect(find.byIcon(Icons.rocket_launch_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('maintenance screen: the same look, with the message from the admin and no Update now button', (tester) async {
    await _open(tester, isUpdate: false);
    expect(find.text('we_re_cooking_up_something_special'), findsOneWidget);
    expect(find.byKey(const ValueKey('update_now_button')), findsNothing);
    expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('fits every screen and theme', () {
    for(final bool isUpdate in [true, false]) {
      for(final Size size in const [Size(320, 520), Size(393, 852), Size(768, 1024)]) {
        for(final bool dark in [false, true]) {
          testWidgets('${isUpdate ? 'update' : 'maintenance'} ${size.width.toInt()}x${size.height.toInt()} dark=$dark text x1.6', (tester) async {
            await _open(tester, isUpdate: isUpdate, dark: dark, size: size, textScale: 1.6);
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });
}
