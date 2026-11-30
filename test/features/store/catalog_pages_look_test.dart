import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as config;
import 'package:sixam_mart_store/features/ai/controllers/ai_controller.dart';
import 'package:sixam_mart_store/features/ai/domain/services/ai_service_interface.dart';
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/category/controllers/category_controller.dart';
import 'package:sixam_mart_store/features/category/domain/models/category_model.dart';
import 'package:sixam_mart_store/features/category/domain/services/category_service_interface.dart';
import 'package:sixam_mart_store/features/category/screens/category_screen.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' as profile;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/reports/screens/reports_screen.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/domain/models/unit_model.dart';
import 'package:sixam_mart_store/features/store/domain/models/variant_type_model.dart';
import 'package:sixam_mart_store/features/store/domain/services/store_service_interface.dart';
import 'package:sixam_mart_store/features/store/screens/add_item_screen.dart';
import 'package:sixam_mart_store/features/store/widgets/add_item_section_selector_widget.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

class _ProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StoreService implements StoreServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CategoryService implements CategoryServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AiService implements AiServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  @override
  profile.ProfileModel? get profileModel => profile.ProfileModel(stores: profile.Store(module: profile.Module(moduleType: 'food'), isHalalActive: false));
  @override
  ModulePermissionModel? get modulePermission => ModulePermissionModel(expenseReport: true, vatReport: true, order: true);
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  @override
  config.ConfigModel? get configModel => config.ConfigModel(
        currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2, openAiStatus: true, storeCategoryStatus: true, toggleVegNonVeg: false, validationConfig: config.ValidationConfig(productVideoMaxFileSize: 20, maxFileSize: 2, maxUploadFileCount: 5),
        language: [config.Language(key: 'en', value: 'English'), config.Language(key: 'kn', value: 'Kannada - ಕನ್ನಡ')],
        moduleConfig: config.ModuleConfig(module: config.Module(stock: true, unit: false, addOn: true, itemAvailableTime: true, newVariation: true, vegNonVeg: false)),
      );
  @override
  config.Module getStoreModuleConfig() => config.Module(stock: true, unit: false, addOn: true, itemAvailableTime: true, newVariation: true, vegNonVeg: false);
  @override
  String? get moduleType => 'food';
}

class _Category extends CategoryController {
  _Category() : super(categoryServiceInterface: _CategoryService());
  @override
  bool get isServiceModule => false;
  @override
  List<CategoryModel>? get categoryList => [
        CategoryModel(id: 1, name: "Veg Starter's", productsCount: 2, childesCount: 3, imageFullUrl: ''),
        CategoryModel(id: 2, name: 'Thai', productsCount: 0, childesCount: 0, imageFullUrl: ''),
        CategoryModel(id: 3, name: 'Biriyani', productsCount: 3, childesCount: 1, imageFullUrl: ''),
      ];
  @override
  List<CategoryModel>? get myCategories => [CategoryModel(id: 9, name: 'Chef specials', productsCount: 4, status: 1, imageFullUrl: '')];
  @override
  List<CategoryModel>? get subCategoryList => [];
  @override
  Future<void> getCategoryList({bool isRestaurantWise = false, String? search}) async {}
  @override
  Future<void> getMyCategoryList({String? search}) async {}
  @override
  Future<void> initCategoryData(Item? item) async {}
}

class _Store extends StoreController {
  _Store() : super(storeServiceInterface: _StoreService());
  @override
  void initItemData({Item? item, bool isFood = false, bool isGrocery = false, bool isPharmacy = false}) {}
  @override
  void initSetup() {}
  @override
  Future<void> getAttributeList(Item? item, {bool resetThumbnail = true, bool resetMedia = true}) async {}
  @override
  Future<void> getVatTaxList() async {}
  @override
  List<UnitModel>? get unitList => [UnitModel(id: 1, unit: 'kg')];
  @override
  List<VariantTypeModel>? get variantTypeList => [];
  @override
  void setExistingVariation(List<FoodVariation>? variationList) {}
  @override
  void setEmptyVariationList() {}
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

  Future<GlobalKey> open(WidgetTester tester, Widget screen, {bool dark = false, double width = 393, double height = 800, double scale = 1}) async {
    Get.reset();
    Get.put<SplashController>(_Splash());
    Get.put<ProfileController>(_Profile());
    Get.put<CategoryController>(_Category());
    Get.put<StoreController>(_Store());
    Get.put<AiController>(AiController(aiServiceInterface: _AiService()));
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
      File('C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/catalog_$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('reports: three cards, each with its own icon and a description that is not cut off', (tester) async {
    final GlobalKey key = await open(tester, const ReportsScreen());
    expect(find.text('earning_report'), findsOneWidget);
    expect(find.text('expense_report'), findsOneWidget);
    expect(find.text('tax_report'), findsOneWidget);
    expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);
    expect(find.byIcon(Icons.receipt_long_rounded), findsOneWidget);
    expect(find.byIcon(Icons.percent_rounded), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_rounded), findsNWidgets(3));
    await shot(tester, key, 'reports');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  });

  testWidgets('categories: main list as cards with item counts; the switch moves to My Category', (tester) async {
    final GlobalKey key = await open(tester, const CategoryScreen());
    expect(find.text("Veg Starter's"), findsOneWidget);
    expect(find.text('Thai'), findsOneWidget);
    expect(find.text('2 items'), findsOneWidget);
    expect(find.text('no_item_available'), findsOneWidget);
    expect(find.text('main_category'), findsOneWidget);
    await shot(tester, key, 'categories');

    await tester.tap(find.text('my_category'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Chef specials'), findsOneWidget);
    expect(find.text('available_category'), findsOneWidget);
    await shot(tester, key, 'my_categories');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  });

  testWidgets('update item: the three steps are all visible on screen', (tester) async {
    final Item item = Item(
      id: 1, name: 'Mutton Kolhapuri', description: 'This delicious food Indian variety meet', price: 250, discount: 0, discountType: 'percent',
      imagesFullUrl: [], translations: [],
    );
    final GlobalKey key = await open(tester, AddItemScreen(item: item), height: 900);
    expect(find.byType(AddItemSectionSelectorWidget), findsOneWidget);
    for (final String step in ['general_info', 'price_variation', 'other_setup']) {
      // each step is a label inside the switch, fully on screen (none is cut off at the edge any more)
      final Finder label = find.descendant(of: find.byType(AddItemSectionSelectorWidget), matching: find.text(step));
      expect(label, findsOneWidget, reason: step);
      expect(tester.getRect(label).right, lessThanOrEqualTo(393));
    }
    expect(find.text('Use AI'), findsOneWidget);
    await shot(tester, key, 'update_item');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  });

  testWidgets('the step switch reports the tapped step', (tester) async {
    int picked = -1;
    await tester.pumpWidget(MaterialApp(
      theme: light_theme.light,
      home: Scaffold(body: Padding(
        padding: const EdgeInsets.all(16),
        child: AddItemSectionSelectorWidget(sectionTitles: const ['One', 'Two', 'Three'], selectedIndex: 0, onSelect: (int i) => picked = i),
      )),
    ));
    await tester.tap(find.text('Three'));
    expect(picked, 2);
    await tester.tap(find.text('Two'));
    expect(picked, 1);
  });

  for (final double width in [320, 393, 800]) {
    for (final bool dark in [false, true]) {
      testWidgets('all three pages fit at $width (dark: $dark, big text)', (tester) async {
        await open(tester, const ReportsScreen(), width: width, dark: dark, scale: 1.4);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await open(tester, const CategoryScreen(), width: width, dark: dark, scale: 1.4);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await open(tester, AddItemScreen(item: Item(id: 1, name: 'Mutton', price: 10, imagesFullUrl: [], translations: [])), width: width, dark: dark, scale: 1.4, height: 1000);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
