import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/widgets/item_shimmer_widget.dart';
import 'package:sixam_mart_store/common/widgets/item_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/widgets/store_header_widgets.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

class _FakeSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSplashController extends SplashController {
  _FakeSplashController() : super(splashServiceInterface: _FakeSplashService());
  @override
  ConfigModel? get configModel => ConfigModel(currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2);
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
  });

  Widget host(Widget child, double width, ThemeData theme) => MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: GetMaterialApp(
          theme: theme,
          home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: SizedBox(width: width - 32, child: child))),
        ),
      );

  for (final double width in [320, 360, 412]) {
    for (final bool dark in [false, true]) {
      testWidgets('item card, shimmer, announcement and stats fit at $width wide (dark: $dark)', (tester) async {
        final Item busy = Item(
          id: 1, name: 'A very long dish name that keeps going and going', imageFullUrl: null,
          price: 1200, discount: 15.5, storeDiscount: 0, discountType: 'percent', veg: 1,
          avgRating: 4.5, ratingCount: 120, stock: 250,
        );
        final Widget content = Builder(builder: (context) {
          final ProfileTokens t = ProfileTokens.of(context);
          return Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(height: 120, child: Padding(padding: const EdgeInsets.only(bottom: 10), child: ItemWidget(item: busy, index: 0, length: 1, inStore: true))),
            const ItemShimmerWidget(isEnabled: true, hasDivider: false),
            StoreAnnouncementCard(t: t, onCreate: () {}),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: StoreStatTile(t: t, label: 'Ratings', icon: '<circle cx="12" cy="12" r="9"/>', tone: StoreStatTone.amber, value: const Text('4.5 (1200)'))),
              const SizedBox(width: 10),
              Expanded(child: StoreStatTile(t: t, label: 'Orders', icon: '<circle cx="12" cy="12" r="9"/>', tone: StoreStatTone.blue, value: const Text('20'))),
              const SizedBox(width: 10),
              Expanded(child: StoreStatTile(t: t, label: 'Items', icon: '<circle cx="12" cy="12" r="9"/>', tone: StoreStatTone.green, value: const Text('6'))),
            ]),
          ]);
        });
        await tester.pumpWidget(host(content, width, dark ? dark_theme.dark : light_theme.light));
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
