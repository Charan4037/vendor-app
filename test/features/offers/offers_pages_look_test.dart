import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as config;
import 'package:sixam_mart_store/features/advertisement/controllers/advertisement_controller.dart';
import 'package:sixam_mart_store/features/advertisement/domain/services/advertisement_service_interface.dart';
import 'package:sixam_mart_store/features/advertisement/models/ads_details_model.dart';
import 'package:sixam_mart_store/features/advertisement/models/advertisement_model.dart';
import 'package:sixam_mart_store/features/advertisement/screens/advertisement_details_screen.dart';
import 'package:sixam_mart_store/features/advertisement/screens/advertisement_list_screen.dart';
import 'package:sixam_mart_store/features/advertisement/screens/create_advertisement_screen.dart';
import 'package:sixam_mart_store/features/advertisement/widgets/ads_create_success_bottom_sheet.dart';
import 'package:sixam_mart_store/features/advertisement/widgets/confirmation_bottom_sheet.dart';
import 'package:sixam_mart_store/features/advertisement/widgets/empty_ads_view.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/auth/domain/services/auth_service_interface.dart';
import 'package:sixam_mart_store/features/banner/controllers/banner_controller.dart';
import 'package:sixam_mart_store/features/banner/domain/models/store_banner_list_model.dart';
import 'package:sixam_mart_store/features/banner/domain/services/banner_service_interface.dart';
import 'package:sixam_mart_store/features/banner/screens/add_banner_screen.dart';
import 'package:sixam_mart_store/features/banner/screens/banner_list_screen.dart';
import 'package:sixam_mart_store/features/bogo_offer/controllers/bogo_offer_controller.dart';
import 'package:sixam_mart_store/features/bogo_offer/domain/models/bogo_offer_model.dart';
import 'package:sixam_mart_store/features/bogo_offer/domain/services/bogo_offer_service_interface.dart';
import 'package:sixam_mart_store/features/bogo_offer/screens/bogo_campaign_list_screen.dart';
import 'package:sixam_mart_store/features/bogo_offer/screens/bogo_offer_setup_screen.dart';
import 'package:sixam_mart_store/features/bogo_offer/widgets/bogo_campaign_request_bottom_sheet.dart';
import 'package:sixam_mart_store/features/bogo_offer/widgets/leave_bogo_offer_confirmation_bottom_sheet.dart';
import 'package:sixam_mart_store/features/bogo_offer/widgets/offer_not_visible_bottom_sheet.dart';
import 'package:sixam_mart_store/features/bogo_offer/widgets/reject_admin_request_bottom_sheet.dart';
import 'package:sixam_mart_store/features/bogo_offer/widgets/setup_screen_widgets/bogo_item_details_bottom_sheet.dart';
import 'package:sixam_mart_store/features/campaign/controllers/campaign_controller.dart';
import 'package:sixam_mart_store/features/campaign/domain/models/campaign_model.dart';
import 'package:sixam_mart_store/features/campaign/domain/services/campaign_service_interface.dart';
import 'package:sixam_mart_store/features/campaign/screens/campaign_details_screen.dart';
import 'package:sixam_mart_store/features/campaign/screens/campaign_screen.dart';
import 'package:sixam_mart_store/features/coupon/controllers/coupon_controller.dart';
import 'package:sixam_mart_store/features/coupon/domain/models/coupon_body_model.dart';
import 'package:sixam_mart_store/features/coupon/domain/services/coupon_service_interface.dart';
import 'package:sixam_mart_store/features/coupon/screens/add_coupon_screen.dart';
import 'package:sixam_mart_store/features/coupon/screens/coupon_screen.dart';
import 'package:sixam_mart_store/features/coupon/widgets/coupon_card_dialogue_widget.dart';
import 'package:sixam_mart_store/features/happy_hour/controllers/happy_hour_controller.dart';
import 'package:sixam_mart_store/features/happy_hour/domain/models/happy_hour_model.dart';
import 'package:sixam_mart_store/features/happy_hour/domain/services/happy_hour_service_interface.dart';
import 'package:sixam_mart_store/features/happy_hour/screens/happy_hour_details_screen.dart';
import 'package:sixam_mart_store/features/happy_hour/screens/happy_hour_list_screen.dart';
import 'package:sixam_mart_store/features/happy_hour/widgets/happy_hour_deny_dialog_widget.dart';
import 'package:sixam_mart_store/features/happy_hour/widgets/happy_hour_join_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/happy_hour/widgets/happy_hour_request_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' as profile;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/store/controllers/store_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart';
import 'package:sixam_mart_store/features/store/domain/services/store_service_interface.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;
import 'package:sixam_mart_store/util/images.dart';

class _AuthService implements AuthServiceInterface {
  @override
  bool isNotificationActive() => true;
  @override
  bool isLoggedIn() => false;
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

class _StoreService implements StoreServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CouponService implements CouponServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _BannerService implements BannerServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CampaignService implements CampaignServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _BogoService implements BogoOfferServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _HappyService implements HappyHourServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AdsService implements AdvertisementServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  @override
  profile.ProfileModel? get profileModel => profile.ProfileModel(stores: profile.Store(name: 'Spice Garden Kitchen', selfDeliverySystem: 1, avgRating: 4.5, ratingCount: 12));
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  @override
  config.ConfigModel? get configModel => config.ConfigModel(
        currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2, toggleVegNonVeg: false,
        language: [config.Language(key: 'en', value: 'English'), config.Language(key: 'kn', value: 'Kannada - ಕನ್ನಡ')],
      );
  @override
  String? get moduleType => 'food';
}

class _Store extends StoreController {
  _Store() : super(storeServiceInterface: _StoreService());
  @override
  void pickImage(bool isLogo, bool isRemove) {}
}

class _Coupon extends CouponController {
  _Coupon() : super(couponServiceInterface: _CouponService());
  @override
  List<CouponBodyModel>? get coupons => [
        CouponBodyModel(
          id: 1, title: 'Weekend special', code: 'WEEKEND20', startDate: '2026-01-12T00:00:00.000000Z', expireDate: '2026-02-20T00:00:00.000000Z',
          minPurchase: 200, maxDiscount: 100, discount: 20, discountType: 'percent', couponType: 'default', limit: 2, status: 1, totalUses: 14,
        ),
        CouponBodyModel(
          id: 2, title: 'Flat off', code: 'FLAT50', startDate: '2026-01-01T00:00:00.000000Z', expireDate: '2026-03-01T00:00:00.000000Z',
          minPurchase: 500, maxDiscount: 0, discount: 50, discountType: 'amount', couponType: 'default', limit: 1, status: 0, totalUses: 0,
        ),
      ];
  @override
  Future<void> getCouponList() async {}
}

class _EmptyCoupon extends _Coupon {
  @override
  List<CouponBodyModel>? get coupons => [];
}

class _Banner extends BannerController {
  _Banner() : super(bannerServiceInterface: _BannerService());
  @override
  List<StoreBannerListModel>? get storeBannerList => [
        StoreBannerListModel(id: 1, title: 'Monsoon offer on all biryanis', imageFullUrl: '', defaultLink: 'https://example.com/monsoon-offer-biryani-special'),
        StoreBannerListModel(id: 2, title: 'New thali', imageFullUrl: '', defaultLink: null),
      ];
  @override
  Future<void> getBannerList() async {}
}

class _Campaign extends CampaignController {
  _Campaign() : super(campaignServiceInterface: _CampaignService());
  @override
  List<CampaignModel>? get campaignList => [
        CampaignModel(
          id: 1, title: 'Festival feast week', imageFullUrl: '', description: 'Join the festival feast and get featured on the home page for the whole week.',
          startTime: '10:00', endTime: '22:00', availableDateStarts: '2026-03-01', availableDateEnds: '2026-03-07', vendorStatus: null, isJoined: false,
        ),
        CampaignModel(
          id: 2, title: 'Lunch rush', imageFullUrl: '', description: null,
          startTime: '11:00', endTime: '15:00', availableDateStarts: '2026-03-10', availableDateEnds: '2026-03-17', vendorStatus: 'confirmed', isJoined: true,
        ),
        CampaignModel(
          id: 3, title: 'Late night', imageFullUrl: '', description: 'Late night deals',
          startTime: '21:00', endTime: '23:30', availableDateStarts: '2026-03-20', availableDateEnds: '2026-03-27', vendorStatus: 'pending', isJoined: false,
        ),
      ];
  @override
  Future<void> getCampaignList() async {}
}

class _Bogo extends BogoOfferController {
  _Bogo() : super(bogoOfferServiceInterface: _BogoService());
  @override
  List<BogoOffer>? get bogoOfferList => [
        BogoOffer(
          id: 1, title: 'Buy 2 get 1 free on pizzas', imageFullUrl: '', buyQty: 2, getQty: 1, startDate: '2026-03-01', endDate: '2026-03-31',
          enrollmentState: 'not_joined', isExpired: false, actions: BogoOfferActions(canJoin: true),
        ),
        BogoOffer(
          id: 2, title: 'Burger combo', imageFullUrl: '', buyQty: 1, getQty: 1, startDate: '2026-02-01', endDate: '2026-02-28',
          enrollmentState: 'approved', isExpired: false, actions: BogoOfferActions(canLeave: true), visibilityStatus: 'not_visible', visibilityReasons: ['Out of stock'],
        ),
        BogoOffer(
          id: 3, title: 'Admin invited offer', imageFullUrl: '', buyQty: 1, getQty: 1, startDate: '2026-02-01', endDate: '2026-02-28',
          enrollmentState: 'admin_requested', isExpired: false, actions: BogoOfferActions(canRespond: true),
        ),
        BogoOffer(
          id: 4, title: 'Old offer', imageFullUrl: '', buyQty: 1, getQty: 1, startDate: '2025-01-01', endDate: '2025-01-31',
          enrollmentState: 'rejected', isExpired: true, actions: BogoOfferActions(),
        ),
      ];
  @override
  List<Item>? get bogoItems => [Item(id: 1, name: 'Margherita pizza', storeCategoryName: 'Pizza', imageFullUrl: ''), Item(id: 2, name: 'Veg burger', storeCategoryName: 'Burgers', imageFullUrl: '')];
  @override
  Future<void> getBogoOfferList({required String offset, String? search, String? type, bool isUpdate = true}) async {}
  @override
  Future<void> getBogoOfferItems({String? search, bool isUpdate = true}) async {}
}

class _EmptyBogo extends _Bogo {
  @override
  List<BogoOffer>? get bogoOfferList => [];
}

HappyHourModel _happy(int id, String state, {bool running = false, bool canJoin = false, bool canRespond = false, bool canCancel = false, bool canLeave = false}) => HappyHourModel(
      id: id, title: 'Evening happy hour #$id', shortDescription: 'Get a flat discount on every order placed between 4 and 7 in the evening, every weekday.',
      coverImageFullUrl: '', discount: 15, minOrderAmount: 200, isPermanent: false, durationType: 'weekly', weeklyDays: ['monday', 'tuesday'],
      startDate: '2026-03-01', endDate: '2026-03-31', startTime: '16:00', endTime: '19:00', isRunningNow: running, enrollmentState: state,
      actions: HappyHourActions(canJoin: canJoin, canRespond: canRespond, canCancel: canCancel, canLeave: canLeave),
    );

class _Happy extends HappyHourController {
  _Happy() : super(happyHourServiceInterface: _HappyService());
  @override
  List<HappyHourModel>? get happyHourList => [
        _happy(1, 'approved', running: true, canLeave: true),
        _happy(2, 'pending', canCancel: true),
        _happy(3, 'admin_requested', canRespond: true),
        _happy(4, 'not_joined', canJoin: true),
        _happy(5, 'rejected'),
      ];
  @override
  HappyHourModel? get happyHourDetails => _happy(3, 'rejected', running: true, canRespond: true)..ineligibleReason = 'Your store is outside the zone'..isEligible = false;
  @override
  HappyHourBodyModel? get happyHourBody => HappyHourBodyModel(totalSize: 5, all: 5, notJoined: 1, pending: 1, adminRequested: 1, approved: 1, rejected: 1);
  @override
  int? countOf(String type) => type == 'all' ? 5 : 1;
  @override
  Future<void> getHappyHourList({int offset = 1, bool reload = false}) async {}
  @override
  Future<void> getHappyHourDetails(int id, {bool reload = true}) async {}
}

Adds _ad(int id, String status, int active, String type) => Adds(
      id: id, addType: type, title: 'Summer sale', description: 'Big summer sale', startDate: '2026-03-01', endDate: '2026-03-31',
      status: status, active: active, createdAt: '2026-02-20T10:15:30.000000Z', isPaid: 1,
    );

class _Ads extends AdvertisementController {
  _Ads() : super(advertisementServiceInterface: _AdsService()) {
    advertisementModel = AdvertisementModel(all: 5, pending: 1, running: 1, approved: 1, expired: 1, denied: 1, paused: 1);
  }
  @override
  List<Adds>? get advertisementList => [
        _ad(11, 'approved', 1, 'video_promotion'),
        _ad(12, 'pending', 0, 'store_promotion'),
        _ad(13, 'paused', 0, 'store_promotion'),
        _ad(14, 'denied', 0, 'video_promotion'),
        _ad(15, 'approved', 0, 'store_promotion'),
      ];
  @override
  AdsDetailsModel? get advertisementDetailsModel => AdsDetailsModel(
        id: 12, addType: 'store_promotion', title: 'Summer sale on all thalis', description: 'Big summer sale with many offers across the menu.', startDate: '2026-03-01T00:00:00.000000Z',
        endDate: '2026-03-31T00:00:00.000000Z', status: 'pending', active: 0, createdAt: '2026-02-20T10:15:30.000000Z', isPaid: 0,
        cancellationNote: 'The cover image is blurry', pauseNote: 'Paused while the kitchen is closed', coverImageFullUrl: '', profileImageFullUrl: '',
      );
  @override
  Future<void> getAdvertisementList(String offset, String type) async {}
  @override
  Future<AdsDetailsModel?> getAdvertisementDetails({required int id}) async => null;
}

class _EmptyAds extends _Ads {
  _EmptyAds() {
    advertisementModel = AdvertisementModel(all: 0, pending: 0, running: 0, approved: 0, expired: 0, denied: 0, paused: 0);
  }
  @override
  List<Adds>? get advertisementList => [];
}

void main() {
  const String shotDir = 'C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/helper_offers';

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

  Future<GlobalKey> open(WidgetTester tester, Widget screen, {
    bool dark = false, double width = 393, double height = 800, double scale = 1,
    CouponController? coupon, BogoOfferController? bogo, AdvertisementController? ads,
  }) async {
    Get.reset();
    Get.put<SplashController>(_Splash());
    Get.put<ProfileController>(_Profile());
    Get.put<StoreController>(_Store());
    Get.put<AuthController>(AuthController(authServiceInterface: _AuthService()));
    Get.put<CouponController>(coupon ?? _Coupon());
    Get.put<BannerController>(_Banner());
    Get.put<CampaignController>(_Campaign());
    Get.put<BogoOfferController>(bogo ?? _Bogo());
    Get.put<HappyHourController>(_Happy());
    Get.put<AdvertisementController>(ads ?? _Ads());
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

  Widget sheet(Widget child) => Scaffold(body: Align(alignment: Alignment.bottomCenter, child: child));
  Widget dialog(Widget child) => Scaffold(body: Center(child: child));

  Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
    await tester.runAsync(() async {
      final RenderRepaintBoundary b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image img = await b.toImage(pixelRatio: 2);
      final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$shotDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  }

  final Item pizza = Item(
    id: 1, name: 'Margherita pizza', description: 'Classic pizza with fresh mozzarella and basil.', price: 250, discount: 0, discountType: 'percent', imageFullUrl: '',
    foodVariations: [
      FoodVariation(name: 'Size', type: 'single', min: '0', max: '0', required: 'on', variationValues: [
        VariationValue(level: 'Regular', optionPrice: '0', optionId: '1'),
        VariationValue(level: 'Large', optionPrice: '80', optionId: '2'),
      ]),
      FoodVariation(name: 'Extra toppings', type: 'multi', min: '1', max: '2', required: 'off', variationValues: [
        VariationValue(level: 'Olives', optionPrice: '20', optionId: '3'),
        VariationValue(level: 'Mushroom', optionPrice: '30', optionId: '4'),
      ]),
    ],
    addOns: [AddOns(id: 1, name: 'Extra cheese', price: 30), AddOns(id: 2, name: 'Dip', price: 0)],
  );

  /// Every restyled page, sheet and dialog, built on a fresh screen.
  final Map<String, Widget Function()> pages = {
    'coupon_list': () => const CouponScreen(),
    'coupon_sheet': () => sheet(CouponCardDialogueWidget(couponBody: _Coupon().coupons![0], index: 0)),
    'coupon_add': () => const AddCouponScreen(),
    'banner_list': () => const BannerListScreen(),
    'banner_add': () => const AddBannerScreen(),
    'campaign_list': () => const CampaignScreen(),
    'campaign_details': () => const CampaignDetailsScreen(id: 1),
    'bogo_list': () => const BogoCampaignListScreen(),
    'bogo_setup': () => const BogoOfferSetupScreen(buyQuantity: 2, getQuantity: 1),
    'bogo_item_sheet': () => sheet(BogoItemDetailsBottomSheet(item: pizza)),
    'bogo_leave_sheet': () => sheet(LeaveBogoOfferConfirmationBottomSheet(onConfirm: () {})),
    'bogo_hidden_sheet': () => sheet(const OfferNotVisibleBottomSheet(reasons: ['Out of stock', 'Store is closed today'])),
    'bogo_reject_sheet': () => sheet(RejectAdminRequestBottomSheet(onSubmit: (_) {})),
    'bogo_request_sheet': () => sheet(const BogoCampaignRequestBottomSheet(buyQuantity: 1, getQuantity: 1)),
    'happy_list': () => const HappyHourListScreen(),
    'happy_details': () => const HappyHourDetailsScreen(happyHourId: 3),
    'happy_join_sheet': () => sheet(HappyHourJoinBottomSheetWidget(happyHourModel: _happy(4, 'not_joined', canJoin: true))),
    'happy_request_sheet': () => sheet(HappyHourRequestBottomSheetWidget(happyHourModel: _happy(3, 'admin_requested'))),
    'happy_deny_dialog': () => dialog(HappyHourDenyDialogWidget(onSubmit: (_) {})),
    'ads_list': () => const AdvertisementListScreen(),
    'ads_details': () => const AdvertisementDetailsScreen(id: 12),
    'ads_create': () => const CreateAdvertisementScreen(),
    'ads_confirm_sheet': () => sheet(ConfirmationBottomSheet(image: Images.deleteDialogIcon, title: 'confirm_delete_dialog_title', description: 'confirm_delete_dialog_description', status: 'delete_ads', yesButtonPressed: () {})),
    'ads_pause_sheet': () => sheet(ConfirmationBottomSheet(image: Images.pauseDialogIcon, title: 'pause_dialog_title', description: 'pause_dialog_description', status: 'pause_ads', yesButtonPressed: () {})),
    'ads_success_sheet': () => sheet(const AdsCreateSuccessBottomSheet()),
  };

  testWidgets('coupons: cards with code, discount, dates and a status pill', (tester) async {
    final GlobalKey key = await open(tester, const CouponScreen());
    expect(find.text('WEEKEND20'), findsOneWidget);
    expect(find.text('FLAT50'), findsOneWidget);
    expect(find.text('running'), findsOneWidget);
    expect(find.text('paused'), findsOneWidget);
    await shot(tester, key, 'coupon_list');
    await close(tester);
  });

  testWidgets('coupons: empty state', (tester) async {
    final GlobalKey key = await open(tester, const CouponScreen(), coupon: _EmptyCoupon());
    expect(find.text('no_coupon_found'), findsOneWidget);
    await shot(tester, key, 'coupon_empty');
    await close(tester);
  });

  testWidgets('bogo: empty state', (tester) async {
    final GlobalKey key = await open(tester, const BogoCampaignListScreen(), bogo: _EmptyBogo());
    expect(find.text('no_bogo_offer_found'), findsOneWidget);
    await shot(tester, key, 'bogo_empty');
    await close(tester);
  });

  testWidgets('advertisements: empty state with the create button', (tester) async {
    final GlobalKey key = await open(tester, const AdvertisementListScreen(), ads: _EmptyAds());
    expect(find.byType(EmptyAdsView), findsOneWidget);
    expect(find.text('create_ads'), findsOneWidget);
    await shot(tester, key, 'ads_empty');
    await close(tester);
  });

  testWidgets('happy hour: chips switch the type', (tester) async {
    final GlobalKey key = await open(tester, const HappyHourListScreen());
    expect(find.text('approved'), findsWidgets);
    await tester.tap(find.text('pending').first);
    await tester.pump(const Duration(milliseconds: 200));
    await shot(tester, key, 'happy_list_tapped');
    await close(tester);
  });

  testWidgets('language switch changes the form field', (tester) async {
    await open(tester, const AddBannerScreen());
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('Kannada - ಕನ್ನಡ'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  for (final MapEntry<String, Widget Function()> entry in pages.entries) {
    testWidgets('screenshot ${entry.key}', (tester) async {
      final GlobalKey key = await open(tester, entry.value(), height: 900);
      expect(tester.takeException(), isNull);
      await shot(tester, key, entry.key);
      await close(tester);
    });

    testWidgets('screenshot ${entry.key} dark', (tester) async {
      final GlobalKey key = await open(tester, entry.value(), height: 900, dark: true);
      expect(tester.takeException(), isNull);
      await shot(tester, key, '${entry.key}_dark');
      await close(tester);
    });
  }

  for (final double width in [320, 393]) {
    for (final bool dark in [false, true]) {
      testWidgets('nothing overflows at $width (dark: $dark, big text)', (tester) async {
        for (final MapEntry<String, Widget Function()> entry in pages.entries) {
          await open(tester, entry.value(), width: width, dark: dark, scale: 1.4, height: 900);
          final dynamic error = tester.takeException();
          expect(error, isNull, reason: '${entry.key} at $width dark=$dark: $error');
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 12));
        }
      });
    }
  }
}
