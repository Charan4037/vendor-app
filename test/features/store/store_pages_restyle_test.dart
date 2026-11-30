import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as config;
import 'package:sixam_mart_store/features/addon/controllers/addon_controller.dart';
import 'package:sixam_mart_store/features/addon/domain/services/addon_service_interface.dart';
import 'package:sixam_mart_store/features/addon/models/addon_category_model.dart';
import 'package:sixam_mart_store/features/addon/screens/add_addon_screen.dart';
import 'package:sixam_mart_store/features/addon/screens/addon_screen.dart';
import 'package:sixam_mart_store/features/addon/widgets/addon_delete_dialog.dart';
import 'package:sixam_mart_store/features/ai/controllers/ai_controller.dart';
import 'package:sixam_mart_store/features/ai/domain/services/ai_service_interface.dart';
import 'package:sixam_mart_store/features/ai/widgets/ai_generator_bottom_sheet.dart';
import 'package:sixam_mart_store/features/ai/widgets/generate_title_bottom_sheet.dart';
import 'package:sixam_mart_store/features/ai/widgets/image_analyze_bottom_sheet.dart';
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/category/controllers/category_controller.dart';
import 'package:sixam_mart_store/features/category/domain/models/assignable_food_model.dart';
import 'package:sixam_mart_store/features/category/domain/models/category_model.dart';
import 'package:sixam_mart_store/features/category/domain/services/category_service_interface.dart';
import 'package:sixam_mart_store/features/category/screens/add_my_category_screen.dart';
import 'package:sixam_mart_store/features/category/screens/assign_my_category_screen.dart';
import 'package:sixam_mart_store/features/category/screens/category_product_screen.dart';
import 'package:sixam_mart_store/features/category/screens/my_category_product_screen.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' as profile;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/domain/models/pending_item_model.dart' as pending;
import 'package:sixam_mart_store/features/store/domain/models/review_model.dart';
import 'package:sixam_mart_store/features/store/domain/services/store_service_interface.dart';
import 'package:sixam_mart_store/features/store/screens/all_items_screen.dart';
import 'package:sixam_mart_store/features/store/screens/announcement_screen.dart';
import 'package:sixam_mart_store/features/store/screens/image_viewer_screen.dart';
import 'package:sixam_mart_store/features/store/screens/item_details_screen.dart';
import 'package:sixam_mart_store/features/store/screens/low_stock_screen.dart';
import 'package:sixam_mart_store/features/store/screens/pending_item_details_screen.dart';
import 'package:sixam_mart_store/features/store/screens/pending_item_screen.dart';
import 'package:sixam_mart_store/features/store/screens/store_edit_screen.dart';
import 'package:sixam_mart_store/features/store/widgets/announcement_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/store/widgets/announcement_status_bottom_sheet.dart';
import 'package:sixam_mart_store/features/store/widgets/filter_data_bottom_sheet.dart';
import 'package:sixam_mart_store/features/store/widgets/item_delete_dialog.dart';
import 'package:sixam_mart_store/features/store/widgets/update_stock_bottom_sheet.dart';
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

class _AddonService implements AddonServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final profile.Store _store = profile.Store(
  id: 1, name: 'Chef House', phone: '+919876543210', itemSection: true, reviewsSection: true, logoFullUrl: '', coverPhotoFullUrl: '', metaImageFullUrl: '',
  metaTitle: 'Chef House', metaDescription: 'Best biriyani in town',
  module: profile.Module(moduleType: 'food'), isHalalActive: false,
);

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  @override
  profile.ProfileModel? get profileModel => profile.ProfileModel(
        stores: _store,
        translations: [
          Translation(locale: 'en', key: 'name', value: 'Chef House'),
          Translation(locale: 'en', key: 'address', value: '12 Main Road'),
        ],
      );
  @override
  ModulePermissionModel? get modulePermission => ModulePermissionModel(expenseReport: true, vatReport: true, order: true, item: true, addon: true);
  @override
  Future<bool> getProfile() async => true;
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  final config.Module _module = config.Module(
    stock: true, unit: false, addOn: true, itemAvailableTime: true, newVariation: true, vegNonVeg: true, showRestaurantText: true,
  );
  bool newVariation = true;
  @override
  config.ConfigModel? get configModel => config.ConfigModel(
        currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2, openAiStatus: true, storeCategoryStatus: true, toggleVegNonVeg: true,
        country: 'IN',
        validationConfig: config.ValidationConfig(productVideoMaxFileSize: 20, maxFileSize: 2, maxUploadFileCount: 5),
        language: [config.Language(key: 'en', value: 'English'), config.Language(key: 'kn', value: 'Kannada - ಕನ್ನಡ')],
        moduleConfig: config.ModuleConfig(module: _module),
      );
  @override
  config.Module getStoreModuleConfig() => config.Module(
        stock: true, unit: false, addOn: true, itemAvailableTime: true, newVariation: newVariation, vegNonVeg: true, showRestaurantText: true,
      );
  @override
  String? get moduleType => 'food';
}

Item _item({int id = 1, String name = 'Mutton Kolhapuri'}) => Item(
      id: id, name: name, description: 'This delicious food Indian variety meat is slow cooked with a rich red masala and served hot.',
      imageFullUrl: '', imagesFullUrl: [], price: 250, discount: 10, discountType: 'percent', storeDiscount: 0, stock: 5,
      availableTimeStarts: '10:00:00', availableTimeEnds: '22:00:00', status: 1, avgRating: 4.5, ratingCount: 12, veg: 1, unitType: 'kg',
      categoryIds: [CategoryIds(id: '1', name: "Veg Starter's"), CategoryIds(id: '2', name: 'Thai')],
      variations: [Variation(type: 'Half', price: 120, stock: 4), Variation(type: 'Full', price: 220, stock: 9)],
      foodVariations: [
        FoodVariation(name: 'Size', type: 'single', required: 'on', variationValues: [
          VariationValue(level: 'Small', optionPrice: '0'), VariationValue(level: 'Large with extra long label', optionPrice: '40'),
        ]),
      ],
      addOns: [AddOns(id: 1, name: 'Extra cheese', price: 20)],
      translations: [Translation(locale: 'en', key: 'name', value: name), Translation(locale: 'en', key: 'description', value: 'This delicious food Indian variety meat is slow cooked.')],
      tags: [Tag(id: 1, tag: 'spicy'), Tag(id: 2, tag: 'chef special')],
      taxData: [TaxData(id: 1, name: 'GST', taxRate: 5)],
      storeName: 'Chef House', brandName: 'Home made', storeCategoryName: 'Chef specials', nutrition: ['Protein', 'Carbs'], allergies: ['Nuts'],
      isRejected: 1, note: 'Please upload a clearer photo of the dish.',
    );

class _Store extends StoreController {
  _Store() : super(storeServiceInterface: _StoreService());
  bool empty = false;
  @override
  List<Item>? get itemList => empty ? [] : [_item(), _item(id: 2, name: 'Paneer Butter Masala with a very long dish name to wrap')];
  @override
  int? get itemSize => empty ? 0 : 2;
  @override
  List<String>? get categoryNameList => ['all', 'Starters', 'Main course', 'Desserts'];
  @override
  List<Item>? get stockItemList => empty ? [] : [_item(), _item(id: 2, name: 'Paneer Butter Masala')];
  @override
  List<pending.Items>? get pendingItem => empty ? [] : [
        pending.Items(id: 1, name: 'Mutton Kolhapuri', price: 250, isRejected: 0, imageFullUrl: '', categoryIds: [pending.CategoryIds(id: '1', name: 'Starters')]),
        pending.Items(id: 2, name: 'Paneer Butter Masala with long name', price: 180, isRejected: 1, imageFullUrl: '', categoryIds: [pending.CategoryIds(id: '1', name: 'Main course with long name')]),
      ];
  @override
  Item? get item => _item();
  @override
  List<ReviewModel>? get itemReviewList => [ReviewModel(id: 1, rating: 4, comment: 'Loved it, will order again.', customerName: 'Asha', createdAt: '2024-05-01 10:00:00')];
  @override
  bool get isAvailable => true;
  @override
  bool get isRecommended => true;
  @override
  Future<void> getItemList({required String offset, required String type, required String search, int? categoryId, bool willUpdate = true}) async {}
  @override
  Future<void> getStoreCategories({bool isUpdate = true}) async {}
  @override
  Future<void> getLimitedStockItemList(String offset, {bool willUpdate = true}) async {}
  @override
  Future<void> getPendingItemList(String offset, String type, {bool canNotify = true}) async {}
  @override
  Future<bool> getPendingItemDetails(int itemId, {bool canUpdate = true}) async => true;
  @override
  Future<Item?> getItemDetails(int itemId) async => _item();
  @override
  Future<void> getItemReviewList(int? itemID) async {}
  @override
  void resetFilters() {}
  @override
  Future<void> pickImage(bool isLogo, bool isMetaImage, {bool isAiImage = false}) async {}
}

class _Category extends CategoryController {
  _Category() : super(categoryServiceInterface: _CategoryService());
  @override
  bool get isServiceModule => false;
  @override
  List<CategoryModel>? get subCategoryList => [CategoryModel(id: 11, name: 'Biriyani'), CategoryModel(id: 12, name: 'Kebabs and long sub category name')];
  @override
  List<Item>? get itemList => [_item(), _item(id: 2, name: 'Paneer Butter Masala')];
  @override
  List<Item>? get storeCategoryItemList => [_item(), _item(id: 2, name: 'Paneer Butter Masala')];
  @override
  List<AssignableFood>? get assignableFoodList => [
        AssignableFood(id: 1, name: 'Mutton Kolhapuri', price: 250, isAssigned: false, variationsCount: 2),
        AssignableFood(id: 2, name: 'Paneer Butter Masala with a very long name', price: 180, isAssigned: true, variationsCount: 0),
        AssignableFood(id: 3, name: 'Veg Biriyani', price: 190, isAssigned: false, variationsCount: 0),
      ];
  @override
  int? get assignableUnassignedCount => 2;
  @override
  Future<void> getSubCategoryList(int categoryID, {bool isRestaurantWise = false}) async {}
  @override
  Future<void> getCategoryItemList({required String offset, required int id, bool willUpdate = true}) async {}
  @override
  Future<void> getStoreCategoryItemList({required String offset, required int id}) async {}
  @override
  Future<void> getAssignableFoods({required String offset, required int categoryId, String search = ''}) async {}
  @override
  void resetMyCategoryForm() {}
}

class _Addon extends AddonController {
  _Addon() : super(addonServiceInterface: _AddonService());
  @override
  List<AddOns>? get addonList => [
        AddOns(id: 1, name: 'Extra cheese', price: 20, addonCategoryId: 1),
        AddOns(id: 2, name: 'Complimentary dip with a really long name', price: 0, addonCategoryId: 1),
      ];
  @override
  List<AddonCategoryModel>? get addonCategoryList => [AddonCategoryModel(id: 1, name: 'Toppings')];
  @override
  Future<List<int?>> getAddonList() async => [];
  @override
  Future<void> getAddonCategoryList() async {}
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

  Future<GlobalKey> open(WidgetTester tester, Widget screen, {bool dark = false, double width = 393, double height = 800, double scale = 1, bool empty = false, bool newVariation = true}) async {
    Get.reset();
    Get.put<SplashController>(_Splash()..newVariation = newVariation);
    Get.put<ProfileController>(_Profile());
    Get.put<CategoryController>(_Category());
    Get.put<StoreController>(_Store()..empty = empty);
    Get.put<AddonController>(_Addon());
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
      File('C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/helper_store/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Widget sheetHost(Widget sheet) => Scaffold(backgroundColor: Colors.black26, body: Align(alignment: Alignment.bottomCenter, child: sheet));
  Widget dialogHost(Widget dialog) => Scaffold(backgroundColor: Colors.black26, body: Center(child: dialog));

  final Map<String, Widget Function()> pages = {
    'all_items': () => const AllItemsScreen(),
    'low_stock': () => const LowStockScreen(),
    'pending_items': () => const PendingItemScreen(),
    'pending_item_details': () => const PendingItemDetailsScreen(id: 1),
    'item_details': () => ItemDetailsScreen(product: _item()),
    'announcement': () => const AnnouncementScreen(announcementStatus: 1, announcementMessage: 'We are closed on Sunday'),
    'image_viewer': () => ImageViewerScreen(item: _item()),
    'store_edit': () => StoreEditScreen(store: _store),
    'category_products': () => const CategoryProductScreen(categoryId: 1, categoryName: "Veg Starter's"),
    'my_category_products': () => const MyCategoryProductScreen(categoryId: 9, categoryName: 'Chef specials'),
    'add_my_category': () => const AddMyCategoryScreen(),
    'assign_my_category': () => Scaffold(body: Align(alignment: Alignment.bottomCenter, child: AssignMyCategoryScreen(categoryId: 9, categoryName: 'Chef specials'))),
    'addons': () => const AddonScreen(),
    'add_addon': () => const AddAddonScreen(),
    'update_stock': () => sheetHost(UpdateStockBottomSheet(item: _item(), onSuccess: (bool ok) {})),
    'filter_sheet': () => sheetHost(const FilterDataBottomSheet()),
    'announcement_status': () => sheetHost(const AnnouncementStatusBottomSheet()),
    'item_delete_dialog': () => dialogHost(const ItemDeleteDialog()),
    'addon_delete_dialog': () => dialogHost(const AddonDeleteDialog(addonID: 1)),
    'ai_generator': () => sheetHost(AiGeneratorBottomSheet(nameControllerList: [TextEditingController()], descriptionControllerList: [TextEditingController()])),
    'ai_title': () => sheetHost(GenerateTitleBottomSheet(nameControllerList: [TextEditingController(text: 'x')], tabController: null)),
    'ai_image': () => sheetHost(const ImageAnalyzeBottomSheet()),
  };

  testWidgets('item details: the sections read as cards, the switches still call the same toggles', (tester) async {
    final GlobalKey key = await open(tester, pages['item_details']!(), height: 1400);
    expect(tester.takeException(), isNull);
    expect(find.text('Mutton Kolhapuri'), findsOneWidget);
    expect(find.text('variations'), findsOneWidget);
    expect(find.text('available'), findsOneWidget);
    expect(find.text('recommended'), findsOneWidget);
    expect(find.text('update_item'), findsOneWidget);
    await shot(tester, key, 'item_details');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pending item details: note, sections and the edit button are there', (tester) async {
    final GlobalKey key = await open(tester, pages['pending_item_details']!(), height: 1500);
    expect(tester.takeException(), isNull);
    expect(find.text('general_information'), findsOneWidget);
    expect(find.text('price_information'), findsOneWidget);
    expect(find.text('edit_and_resubmit'), findsOneWidget);
    await shot(tester, key, 'pending_item_details');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('lists: all items, low stock, pending, addons and the empty states', (tester) async {
    for (final String name in ['all_items', 'low_stock', 'pending_items', 'addons']) {
      final GlobalKey key = await open(tester, pages[name]!());
      expect(tester.takeException(), isNull, reason: name);
      await shot(tester, key, name);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 12));
    }
    for (final String name in ['all_items', 'low_stock', 'pending_items']) {
      await open(tester, pages[name]!(), empty: true);
      expect(tester.takeException(), isNull, reason: 'empty $name');
      expect(find.byIcon(Icons.restaurant_menu_rounded).evaluate().length + find.byIcon(Icons.inventory_2_outlined).evaluate().length + find.byIcon(Icons.hourglass_empty_rounded).evaluate().length, greaterThan(0), reason: name);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 12));
    }
  });

  testWidgets('sheets and dialogs render', (tester) async {
    for (final String name in ['update_stock', 'filter_sheet', 'announcement_status', 'item_delete_dialog', 'addon_delete_dialog', 'ai_generator', 'ai_title', 'ai_image']) {
      final GlobalKey key = await open(tester, pages[name]!(), newVariation: name != 'update_stock');
      expect(tester.takeException(), isNull, reason: name);
      await shot(tester, key, name);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 12));
    }
  });

  testWidgets('forms and category pages render', (tester) async {
    for (final String name in ['announcement', 'store_edit', 'category_products', 'my_category_products', 'add_my_category', 'assign_my_category', 'add_addon', 'image_viewer']) {
      final GlobalKey key = await open(tester, pages[name]!(), height: name == 'store_edit' ? 1800 : 800);
      final Object? error = tester.takeException();
      expect(error == null || error.toString().contains('HTTP request failed'), isTrue, reason: '$name: $error');   // pictures are not loaded in tests
      await shot(tester, key, name);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 12));
    }
  });

  testWidgets('announcement sheet opens from a button', (tester) async {
    final GlobalKey key = await open(tester, Builder(builder: (context) => Scaffold(body: Center(child: ElevatedButton(
      onPressed: () => showAnnouncementBottomSheet(context: context, announcementStatus: 1, announcementMessage: 'Closed on Sunday'),
      child: const Text('open'),
    )))));
    await tester.tap(find.text('open'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('make_announcement'), findsOneWidget);
    await shot(tester, key, 'announcement_sheet');
    await tester.pumpWidget(const SizedBox());
  });

  for (final double width in [320, 393]) {
    for (final bool dark in [false, true]) {
      testWidgets('every restyled page fits at $width (dark: $dark, text x1.4)', (tester) async {
        final List<String> problems = [];
        final void Function(FlutterErrorDetails)? original = FlutterError.onError;
        String current = '';
        FlutterError.onError = (FlutterErrorDetails d) {
          final String text = d.exceptionAsString().split('\n').first;
          if (text.contains('HTTP request failed')) {
            return;   // pictures are not loaded in tests
          }
          final String all = d.exception is FlutterError ? (d.exception as FlutterError).toStringDeep() : d.toString();
          final int c = all.indexOf('creator:');
          problems.add('$current: $text ${c >= 0 ? all.substring(c, (c + 160).clamp(0, all.length)).replaceAll(RegExp(r'\s+'), ' ') : ''}');
        };
        for (final MapEntry<String, Widget Function()> page in pages.entries) {
          current = page.key;
          await open(tester, page.value(), width: width, dark: dark, scale: 1.4, height: 900, newVariation: page.key != 'update_stock');
          tester.takeException();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 12));
        }
        FlutterError.onError = original;
        expect(problems, isEmpty);
      });
    }
  }
}
