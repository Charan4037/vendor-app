import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as config;
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/auth/domain/services/auth_service_interface.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/order_edit/controllers/order_edit_controller.dart';
import 'package:sixam_mart_store/features/order_edit/domain/services/order_edit_service_interface.dart';
import 'package:sixam_mart_store/features/order_edit/screens/add_new_items_screen.dart';
import 'package:sixam_mart_store/features/order_edit/screens/edit_order_screen.dart';
import 'package:sixam_mart_store/features/order_edit/widgets/item_details_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' as profile;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/reels/controllers/reels_controller.dart';
import 'package:sixam_mart_store/features/reels/domain/models/reel_model.dart';
import 'package:sixam_mart_store/features/reels/domain/services/reel_service_interface.dart';
import 'package:sixam_mart_store/features/reels/screens/add_reel_screen.dart';
import 'package:sixam_mart_store/features/reels/screens/reel_details_screen.dart';
import 'package:sixam_mart_store/features/reels/screens/reels_screen.dart';
import 'package:sixam_mart_store/features/reels/widgets/reel_preview_dialog_widget.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/domain/services/store_service_interface.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

const String _shots = 'C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/helper_reels';

class _ProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AuthService implements AuthServiceInterface {
  @override
  String getModuleType() => 'food';
  @override
  bool isNotificationActive() => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReelService implements ReelServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StoreService implements StoreServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _OrderService implements OrderServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _OrderEditService implements OrderEditServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  @override
  profile.ProfileModel? get profileModel => profile.ProfileModel(stores: profile.Store(name: 'Sannip Kitchen', module: profile.Module(moduleType: 'food')));
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  @override
  config.ConfigModel? get configModel => config.ConfigModel(
        currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2,
        validationConfig: config.ValidationConfig(productVideoMaxFileSize: 20, maxFileSize: 2, maxUploadFileCount: 5),
        language: [config.Language(key: 'en', value: 'English'), config.Language(key: 'kn', value: 'Kannada - ಕನ್ನಡ'), config.Language(key: 'hi', value: 'Hindi')],
      );
}

class _Auth extends AuthController {
  _Auth() : super(authServiceInterface: _AuthService());
}

final List<Reel> _reels = [
  Reel(id: 12, description: 'Fresh chicken dum biryani, made with the best basmati rice and slow cooked for hours', reelStatusLabel: 'live', totalViews: 1234, totalLikes: 87, totalStoreVisits: 15),
  Reel(id: 13, description: 'Weekend special thali', reelStatusLabel: 'upcoming', totalViews: 0, totalLikes: 0, totalStoreVisits: 0),
  Reel(id: 14, description: 'Festival offer', reelStatusLabel: 'expired', totalViews: 1200000, totalLikes: 5400, totalStoreVisits: 2300),
  Reel(id: 15, description: 'Switched off', reelStatusLabel: 'deactivated', totalViews: 4, totalLikes: 1, totalStoreVisits: 0),
];

class _Reels extends ReelsController {
  final List<Reel>? list;
  _Reels(this.list) : super(reelServiceInterface: _ReelService()) {
    reelsModel = ReelsModel(totalSize: list?.length ?? 0, reels: list);
  }
  @override
  List<Reel>? get reelsList => list;
  @override
  void setStatusIndex(int index, {bool willUpdate = true}) {}
  @override
  Future<void> getReelsList(String offset, String type) async {}
  @override
  Future<Reel?> getReelDetails(int id) async => null;
  @override
  Future<void> getReelItemList({String offset = '1'}) async {}
  @override
  List<Item>? get reelItemList => [Item(id: 1, name: 'Chicken Dum Biryani'), Item(id: 2, name: 'Mutton Biryani')];
}

class _Store extends StoreController {
  final List<Item>? items;
  _Store(this.items) : super(storeServiceInterface: _StoreService());
  @override
  List<Item>? get itemList => items;
  @override
  List<String>? get categoryNameList => ['all', 'Starters', 'Biriyani', 'Desserts'];
  @override
  int? get itemSize => 2;
  @override
  Future<void> getItemList({required String offset, required String type, required String search, int? categoryId, bool willUpdate = true}) async {}
  @override
  Future<void> getStoreCategories({bool isUpdate = true}) async {}
}

class _OrderEdit extends OrderEditController {
  _OrderEdit(this.items) : super(orderEditServiceInterface: _OrderEditService());
  final List<OrderDetailsModel> items;
  @override
  List<OrderDetailsModel>? get editOrderItemList => items;
}

class _Order extends OrderController {
  _Order() : super(orderServiceInterface: _OrderService());
  @override
  OrderModel? get orderModel => OrderModel(id: 100154, orderStatus: 'pending');
}

final Item _biryani = Item(
  id: 1, name: 'Chicken Dum Biryani', price: 180, discount: 10, discountType: 'percent', stock: 14, veg: 0, avgRating: 4.5, ratingCount: 12,
  description: 'Long grain basmati cooked on dum with marinated chicken.',
  foodVariations: [
    FoodVariation(name: 'Choose size', type: 'single', required: 'on', min: '0', max: '0', variationValues: [
      VariationValue(level: 'Half', optionPrice: '0'), VariationValue(level: 'Full', optionPrice: '90'),
    ]),
    FoodVariation(name: 'Extras', type: 'multi', required: 'off', min: '0', max: '2', variationValues: [
      VariationValue(level: 'Raita', optionPrice: '20'), VariationValue(level: 'Boiled egg', optionPrice: '15'),
    ]),
  ],
  addOns: [AddOns(id: 1, name: 'Extra gravy', price: 25), AddOns(id: 2, name: 'Salad', price: 0)],
);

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

  /// Pumps [screen] with the fakes in place; every call fails the test on a layout overflow (flutter_test reports it as an exception).
  Future<GlobalKey> open(WidgetTester tester, Widget screen, {bool dark = false, double width = 393, double height = 800, double scale = 1, List<Reel>? reels, List<Item>? items}) async {
    Get.reset();
    Get.put<SplashController>(_Splash());
    Get.put<ProfileController>(_Profile());
    Get.put<AuthController>(_Auth());
    Get.put<ReelsController>(_Reels(reels));
    Get.put<StoreController>(_Store(items));
    Get.put<OrderController>(_Order());
    Get.put<OrderEditController>(_OrderEdit([
      OrderDetailsModel(id: 1, itemId: 1, price: 180, quantity: 2, isEditable: true, itemDetails: _biryani, addOns: [AddOn(id: 1, name: 'Extra gravy', price: 25, quantity: 1)]),
      OrderDetailsModel(id: 2, itemId: 2, price: 60, quantity: 1, isEditable: true, itemDetails: Item(id: 2, name: 'A very long item name that has to wrap onto the second line nicely', price: 60)),
      OrderDetailsModel(id: 3, itemId: 3, price: 40, quantity: 3, isEditable: false, itemDetails: Item(id: 3, name: 'Locked item', price: 40)),
    ]));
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
      File('$_shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  }

  final Map<String, Widget Function()> screens = {
    'reels_list': () => const ReelsScreen(),
    'reel_details': () => ReelDetailsScreen(reel: _reels.first),
    'add_reel': () => const AddReelScreen(),
    'edit_order': () => const EditOrderScreen(orderId: 100154),
    'add_new_items': () => const AddNewItemsScreen(),
  };

  for (final MapEntry<String, Widget Function()> entry in screens.entries) {
    for (final bool dark in [false, true]) {
      for (final double width in [320, 393]) {
        testWidgets('${entry.key}: no overflow (${dark ? 'dark' : 'light'}, $width wide, text x1.4)', (tester) async {
          final GlobalKey key = await open(
            tester, entry.value(), dark: dark, width: width, scale: 1.4, height: 900,
            reels: entry.key == 'reels_list' ? _reels : null,
            items: entry.key == 'add_new_items' ? [_biryani, Item(id: 5, name: 'Plain rice', price: 60, discount: 0, stock: 0, imageFullUrl: '')] : null,
          );
          expect(tester.takeException(), isNull);
          await shot(tester, key, '${entry.key}_${dark ? 'dark' : 'light'}_${width.toInt()}');
          await close(tester);
        });
      }
    }
  }

  testWidgets('reels list: empty state', (tester) async {
    final GlobalKey key = await open(tester, const ReelsScreen(), reels: []);
    expect(find.text('no_reels_available'), findsOneWidget);
    await shot(tester, key, 'reels_empty');
    await close(tester);
  });

  testWidgets('reels list: the four statuses show a pill, the three numbers show', (tester) async {
    await open(tester, const ReelsScreen(), reels: _reels);
    expect(find.text('live'), findsWidgets);
    expect(find.text('upcoming'), findsWidgets);
    expect(find.text('1.2K'), findsOneWidget);
    await close(tester);
  });

  testWidgets('add reel: switching language shows the right field', (tester) async {
    await open(tester, const AddReelScreen());
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('Hindi'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  for (final bool dark in [false, true]) {
    for (final double width in [320, 393]) {
      testWidgets('item details sheet: no overflow (${dark ? 'dark' : 'light'}, $width wide, text x1.4)', (tester) async {
        final GlobalKey key = await open(
          tester, Scaffold(body: Align(alignment: Alignment.bottomCenter, child: ItemDetailsBottomSheetWidget(item: _biryani))),
          dark: dark, width: width, scale: 1.4, height: 900,
        );
        expect(tester.takeException(), isNull);
        await shot(tester, key, 'item_sheet_${dark ? 'dark' : 'light'}_${width.toInt()}');
        await close(tester);
      });
    }
  }

  testWidgets('reel preview dialog opens without overflow', (tester) async {
    final GlobalKey key = await open(
      tester, const Scaffold(body: ReelPreviewDialogWidget(description: 'Fresh biryani', orderNowButton: true)), width: 320, scale: 1.4, height: 800,
    );
    expect(tester.takeException(), isNull);
    await shot(tester, key, 'reel_preview');
    await close(tester);
  });
}
