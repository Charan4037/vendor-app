import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_icons.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/services/store_service_interface.dart';
import 'package:sixam_mart_store/features/store/widgets/daily_time_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/store_settings_widgets.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

class _FakeSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSplashController extends SplashController {
  _FakeSplashController() : super(splashServiceInterface: _FakeSplashService());
  @override
  ConfigModel? get configModel => ConfigModel(currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2, timeformat: '12');
}

class _FakeStoreService implements StoreServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStoreController extends StoreController {
  _FakeStoreController() : super(storeServiceInterface: _FakeStoreService());
  @override
  List<Schedules>? get scheduleList => [
        Schedules(day: 0, openingTime: '00:00:00', closingTime: '23:58:00'),
        Schedules(day: 1, openingTime: '09:00:00', closingTime: '14:00:00'),
        Schedules(day: 1, openingTime: '17:00:00', closingTime: '23:30:00'),
      ];
  @override
  bool get scheduleLoading => false;
}

void main() {
  setUpAll(() async {
    final FontLoader loader = FontLoader('Roboto');
    for (final String f in ['Regular', 'Medium', 'Bold']) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/font/Roboto-$f.ttf').readAsBytesSync())));
    }
    await loader.load();
  });

  setUp(() {
    Get.reset();
    Get.put<SplashController>(_FakeSplashController());
    Get.put<StoreController>(_FakeStoreController());
  });

  Widget page(double width, ThemeData theme, GlobalKey key) => MediaQuery(
        data: MediaQueryData(size: Size(width, 900)),
        child: GetMaterialApp(
          theme: theme,
          home: Builder(builder: (context) {
            final ProfileTokens t = ProfileTokens.of(context);
            return Scaffold(
              backgroundColor: t.page,
              body: RepaintBoundary(
                key: key,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    StoreAvailabilityCard(
                      t: t, title: 'Restaurant Availability', isOpen: true, canChange: true, loading: false,
                      notice: 'Turning this off will temporarily close your restaurant. Customers will see your store as Currently Unavailable.',
                      onOpenChanged: (_) {},
                    ),
                    const SizedBox(height: 20),
                    StoreAvailabilityCard(
                      t: t, title: 'Restaurant Availability', isOpen: false, canChange: true, loading: false,
                      notice: 'Closed state.', onOpenChanged: (_) {},
                    ),
                    const SizedBox(height: 20),
                    ConfigSection(t: t, icon: ProfileIcons.delivery, title: 'Order Options', children: [
                      ConfigToggleRow(t: t, title: 'Schedule Order', description: 'When enabled store owner can take scheduled orders from customers.', value: true, onTap: () {}),
                      ConfigToggleRow(t: t, title: 'Home Delivery', description: 'When enabled customers can make home delivery orders from this store.', value: true, onTap: () {}),
                      ConfigToggleRow(t: t, title: 'Take Away', description: 'When enabled customers can place takeaway orders from this store.', value: false, onTap: () {}),
                    ]),
                    const SizedBox(height: 20),
                    ConfigSection(t: t, icon: ProfileIcons.pending, title: 'Operating Hours', children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Column(children: [
                          for (int i = 0; i < 3; i++) ...[
                            DailyTimeWidget(weekDay: i, store: Store()),
                            if (i != 2) Divider(color: t.divider),
                          ],
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 20),
                    ConfigBottomBar(
                      t: t,
                      reset: TextButton(onPressed: () {}, child: const Text('Reset')),
                      update: TextButton(onPressed: () {}, child: const Text('Update')),
                    ),
                  ]),
                ),
              ),
            );
          }),
        ),
      );

  for (final double width in [320, 360, 412]) {
    for (final bool dark in [false, true]) {
      testWidgets('shop settings widgets fit at $width wide (dark: $dark)', (tester) async {
        tester.view.physicalSize = Size(width, 1500);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final GlobalKey key = GlobalKey();
        await tester.pumpWidget(page(width, dark ? dark_theme.dark : light_theme.light, key));
        await tester.pump();
        expect(tester.takeException(), isNull);

        if (width == 360 || (width == 412 && dark)) {
          await tester.runAsync(() async {
            final RenderRepaintBoundary b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
            final ui.Image img = await b.toImage(pixelRatio: 2);
            final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
            File('C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/settings_${width.toInt()}_${dark ? 'dark' : 'light'}.png')
                .writeAsBytesSync(data!.buffer.asUint8List());
          });
        }
      });
    }
  }
}
