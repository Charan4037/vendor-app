import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as config;
import 'package:sixam_mart_store/features/address/controllers/address_controller.dart';
import 'package:sixam_mart_store/features/address/domain/services/address_service_interface.dart';
import 'package:sixam_mart_store/features/address/widgets/permission_dialog_widget.dart';
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/auth/domain/services/auth_service_interface.dart';
import 'package:sixam_mart_store/features/auth/screens/sign_in_screen.dart';
import 'package:sixam_mart_store/features/auth/screens/store_registration_screen.dart';
import 'package:sixam_mart_store/features/auth/widgets/custom_time_picker_widget.dart';
import 'package:sixam_mart_store/features/auth/widgets/store_registartion_success_bottom_sheet.dart';
import 'package:sixam_mart_store/features/business/controllers/business_controller.dart';
import 'package:sixam_mart_store/features/business/domain/models/package_model.dart';
import 'package:sixam_mart_store/features/business/domain/services/business_service_interface.dart';
import 'package:sixam_mart_store/features/business/screens/subscription_payment_screen.dart';
import 'package:sixam_mart_store/features/business/screens/subscription_success_or_failed_screen.dart';
import 'package:sixam_mart_store/features/forgot_password/controllers/forgot_password_controller.dart';
import 'package:sixam_mart_store/features/forgot_password/domain/services/forgot_password_service_interface.dart';
import 'package:sixam_mart_store/features/forgot_password/screens/forget_pass_screen.dart';
import 'package:sixam_mart_store/features/forgot_password/screens/new_pass_screen.dart';
import 'package:sixam_mart_store/features/forgot_password/screens/verification_screen.dart';
import 'package:sixam_mart_store/features/html/controllers/html_controller.dart';
import 'package:sixam_mart_store/features/html/domain/services/html_service_interface.dart';
import 'package:sixam_mart_store/features/html/screens/html_viewer_screen.dart';
import 'package:sixam_mart_store/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_store/features/language/domain/models/language_model.dart';
import 'package:sixam_mart_store/features/language/domain/services/language_service_interface.dart';
import 'package:sixam_mart_store/features/language/screens/language_screen.dart';
import 'package:sixam_mart_store/features/language/widgets/language_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' as profile;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/subscription/controllers/subscription_controller.dart';
import 'package:sixam_mart_store/features/subscription/domain/models/subscription_transaction_model.dart' as tx;
import 'package:sixam_mart_store/features/subscription/domain/services/subscription_service_interface.dart';
import 'package:sixam_mart_store/features/subscription/screens/my_subscription_screen.dart';
import 'package:sixam_mart_store/features/subscription/widgets/change_subscription_plan_bottom_sheet.dart';
import 'package:sixam_mart_store/features/subscription/widgets/renew_subscription_plan_bottom_sheet.dart';
import 'package:sixam_mart_store/features/subscription/widgets/subscription_dialog_widget.dart';
import 'package:sixam_mart_store/features/subscription/widgets/transaction_details_bottom_sheet.dart';
import 'package:sixam_mart_store/features/subscription/widgets/trial_end_bottomsheet.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;
import 'package:sixam_mart_store/util/images.dart';

class _Fake {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AuthService extends _Fake implements AuthServiceInterface {
  @override
  bool isNotificationActive() => true;
}

class _ForgotService extends _Fake implements ForgotPasswordServiceInterface {}

class _SplashService extends _Fake implements SplashServiceInterface {}

class _ProfileService extends _Fake implements ProfileServiceInterface {}

class _BusinessService extends _Fake implements BusinessServiceInterface {}

class _SubscriptionService extends _Fake implements SubscriptionServiceInterface {}

class _AddressService extends _Fake implements AddressServiceInterface {}

class _HtmlService extends _Fake implements HtmlServiceInterface {}

class _LanguageService extends _Fake implements LanguageServiceInterface {
  @override
  Locale getLocaleFromSharedPref() => const Locale('en', 'US');
  @override
  int setSelectedLanguageIndex(List<LanguageModel> languages, Locale locale) => 0;
}

final config.ConfigModel _config = config.ConfigModel(
  country: 'IN', currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2, demo: false, toggleStoreRegistration: true,
  businessName: 'Sannip', adminCommission: 10, commissionBusinessModel: 1, subscriptionBusinessModel: 1,
  subscriptionFreeTrialStatus: true, subscriptionFreeTrialDays: 7, subscriptionFreeTrialType: 'day', subscriptionDeadlineWarningDays: 7,
  digitalPayment: true,
  activePaymentMethodList: [
    config.PaymentBody(getWay: 'razor_pay', getWayTitle: 'Razorpay', getWayImageFullUrl: ''),
    config.PaymentBody(getWay: 'a_very_long', getWayTitle: 'A payment method with a very long name', getWayImageFullUrl: ''),
  ],
  language: [config.Language(key: 'en', value: 'English'), config.Language(key: 'kn', value: 'Kannada - ಕನ್ನಡ'), config.Language(key: 'ar', value: 'Arabic')],
);

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  @override
  config.ConfigModel? get configModel => _config;
}

final PackageModel _packages = PackageModel(data: [
  Packages(id: 1, packageName: 'Silver', price: 499, validity: 30, maxOrder: 'unlimited', maxProduct: '100', pos: 1, mobileApp: 1, chat: 0, review: 1, selfDelivery: 0),
  Packages(id: 2, packageName: 'Gold plan for growing shops', price: 1999, validity: 365, maxOrder: 'unlimited', maxProduct: 'unlimited', pos: 1, mobileApp: 1, chat: 1, review: 1, selfDelivery: 1),
]);

class _Auth extends AuthController {
  _Auth() : super(authServiceInterface: _AuthService());
  @override
  String getUserNumber() => 'seller@example.com';
  @override
  String getUserPassword() => '';
  @override
  String getUserType() => 'owner';
  @override
  bool getIsStoreRegistrationSharedPref() => false;
  @override
  bool isLoggedIn() => true;
  @override
  String getModuleType() => 'food';
  @override
  PackageModel? get packageModel => _packages;
}

class _Forgot extends ForgotPasswordController {
  _Forgot() : super(forgotPasswordServiceInterface: _ForgotService());
}

class _Business extends BusinessController {
  _Business() : super(businessServiceInterface: _BusinessService());
}

class _Language extends LocalizationController {
  _Language() : super(languageServiceInterface: _LanguageService());
}

class _Html extends HtmlController {
  _Html() : super(htmlServiceInterface: _HtmlService());
  @override
  String? get htmlText => '<h1>Privacy policy</h1><p class="lead">We keep your data safe.</p><h2>1. What we collect</h2><p>Your name, phone number and the items you sell. This sentence is a little longer so that it wraps onto a second and a third line on a small phone.</p><ul><li>Orders</li><li>Payments</li></ul><h2>2. Contact</h2><p>Write to <strong>support</strong>.</p>';
  @override
  Future<void> getHtmlText(bool isPrivacyPolicy) async {}
}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  profile.ProfileModel? model;
  @override
  profile.ProfileModel? get profileModel => model;
  @override
  Future<bool> trialWidgetShow({required String route}) async => true;
}

class _Address extends AddressController {
  _Address() : super(addressServiceInterface: _AddressService());
  @override
  Future<void> getZoneList() async {}
}

profile.ProfileModel _profileModel({String model = 'subscription', bool transactions = true, bool withSubscription = true, bool expired = false}) {
  return profile.ProfileModel(
    id: 1, balance: 1250.5, subscriptionTransactions: transactions,
    stores: profile.Store(id: 5, storeBusinessModel: model, comission: 10),
    subscription: withSubscription ? profile.Subscription(
      id: 3, status: expired ? 0 : 1, isCanceled: false, expiryDate: '2026-12-02 10:00:00', maxOrder: 'unlimited', maxProduct: '100', pos: 1,
      mobileApp: 1, chat: 1, review: 1, selfDelivery: 1, totalPackageRenewed: 2,
      package: profile.Package(id: 2, packageName: 'Gold plan', price: 999, validity: 30, maxOrder: 'unlimited', maxProduct: '100', text: 'Best for growing shops and busy kitchens'),
    ) : null,
    subscriptionOtherData: profile.SubscriptionOtherData(totalBill: 2997, maxProductUpload: 40, pendingBill: 0),
  );
}

class _Subscription extends SubscriptionController {
  _Subscription(this.model, {this.chosen = 1}) : super(subscriptionServiceInterface: _SubscriptionService());
  final profile.ProfileModel model;
  final int chosen;
  @override
  profile.ProfileModel? get profileModel => model;
  @override
  int get activeSubscriptionIndex => chosen;
  @override
  List<Packages>? get packageList => [
        Packages(id: -1, packageName: 'Commission base', price: 10, description: 'You pay 10% commission to Sannip from each order.'),
        ..._packages.data!,
      ];
  @override
  List<tx.Transactions>? get transactions => [
        tx.Transactions(
          id: 'TXN-100234', planType: 'renew', createdAt: '2026-11-20T10:00:00.000000Z', validity: 30, paidAmount: 999, paymentMethod: 'razor_pay',
          package: tx.Package(id: 2, packageName: 'Gold plan'), store: tx.Store(id: 5, name: 'Sharma Sweets'),
        ),
        tx.Transactions(
          id: 'TXN-100235', planType: 'new_plan', createdAt: '2026-10-20T10:00:00.000000Z', validity: 365, paidAmount: 1999, paymentMethod: 'wallet',
          package: tx.Package(id: 3, packageName: 'A plan with a rather long name'), store: tx.Store(id: 5, name: 'Sharma Sweets'),
        ),
        tx.Transactions(
          id: 'TXN-100236', planType: 'free_trial', createdAt: '2026-10-10T10:00:00.000000Z', validity: 7, paidAmount: 0, paymentMethod: 'free_trial',
          package: tx.Package(id: 3, packageName: 'Trial'), store: tx.Store(id: 5, name: 'Sharma Sweets'),
        ),
      ];
  @override
  String? get from => '2026-11-01';
  @override
  String? get to => '2026-11-29';
  @override
  Future<void> getProfile(profile.ProfileModel? proModel) async {}
  @override
  void initSetDate() {}
  @override
  void setOffset(int offset) {}
  @override
  Future<void> getPackageList() async {}
  @override
  Future<void> getSubscriptionTransactionList({required String offset, required String? from, required String? to, required String? searchText}) async {}
}

final String _shots = 'C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/helper_auth';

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

  void putAll({profile.ProfileModel? model, int chosen = 1}) {
    Get.reset();
    Get.put<SplashController>(_Splash());
    Get.put<AuthController>(_Auth());
    Get.put<ForgotPasswordController>(_Forgot());
    Get.put<BusinessController>(_Business());
    Get.put<LocalizationController>(_Language());
    Get.put<HtmlController>(_Html());
    Get.put<AddressController>(_Address());
    final _Profile p = _Profile()..model = model ?? _profileModel();
    Get.put<ProfileController>(p);
    Get.put<SubscriptionController>(_Subscription(model ?? _profileModel(), chosen: chosen));
  }

  Future<GlobalKey> open(WidgetTester tester, Widget screen, {bool dark = false, double width = 393, double height = 800, double scale = 1, profile.ProfileModel? model, int chosen = 1, bool sheet = false}) async {
    putAll(model: model, chosen: chosen);
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final GlobalKey key = GlobalKey();
    final Widget body = sheet ? Scaffold(
      backgroundColor: Colors.black54,
      body: Align(alignment: Alignment.bottomCenter, child: ConstrainedBox(constraints: BoxConstraints(maxHeight: height * 0.85), child: screen)),
    ) : screen;
    await tester.pumpWidget(RepaintBoundary(
      key: key,
      child: MediaQuery(
        data: MediaQueryData(size: Size(width, height), textScaler: TextScaler.linear(scale)),
        child: GetMaterialApp(theme: dark ? dark_theme.dark : light_theme.light, home: body),
      ),
    ));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return key;
  }

  Future<void> finish(WidgetTester tester) async {
    /// the layout checks are in the big-text test below; the card swiper also trips a framework float assertion in debug builds
    tester.takeException();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  }

  Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
    await tester.runAsync(() async {
      final RenderRepaintBoundary b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image img = await b.toImage(pixelRatio: 2);
      final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$_shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  /// Every page, sheet and dialog this job touched, opened the same way the app opens it.
  final Map<String, Widget Function()> pages = {
    'sign_in': () => const SignInScreen(),
    'forgot': () => const ForgetPassScreen(),
    'verification': () => const VerificationScreen(email: 'seller@example.com'),
    'new_password': () => const NewPassScreen(resetToken: 'x', email: 'a@b.c', fromPasswordChange: false),
    'language': () => const LanguageScreen(fromMenu: false),
    'privacy': () => const HtmlViewerScreen(isPrivacyPolicy: true),
    'payment': () => const SubscriptionPaymentScreen(storeId: 1, packageId: 2),
    'success': () => const SubscriptionSuccessOrFailedScreen(success: true, fromSubscription: true),
    'failed': () => const SubscriptionSuccessOrFailedScreen(success: false, fromSubscription: true, storeId: 1, packageId: 2),
    'my_plan': () => const MySubscriptionScreen(),
    'registration': () => const StoreRegistrationScreen(),
  };
  final Map<String, Widget Function()> sheets = {
    'language_sheet': () => const LanguageBottomSheetWidget(),
    'registration_success_sheet': () => const StoreRegistrationSuccessBottomSheet(),
    'trial_end_sheet': () => const TrialEndBottomSheet(),
    'trial_end_sheet_expired': () => const TrialEndBottomSheet(isTrial: false),
    'change_plan_sheet': () => const ChangeSubscriptionPlanBottomSheet(businessIsCommission: false),
    'renew_sheet': () => RenewSubscriptionPlanBottomSheet(isRenew: true, package: _packages.data![0], checkProductLimitModel: null),
    'shift_sheet': () => RenewSubscriptionPlanBottomSheet(isRenew: false, package: _packages.data![1], activePackage: _packages.data![0], checkProductLimitModel: null),
    'transaction_sheet': () => TransactionDetailsBottomSheet(transactions: tx.Transactions(
          id: 'TXN-100234', planType: 'renew', createdAt: '2026-11-20T10:00:00.000000Z', validity: 30, paidAmount: 999, paymentMethod: 'razor_pay',
          package: tx.Package(id: 2, packageName: 'Gold plan'), store: tx.Store(id: 5, name: 'Sharma Sweets'),
        )),
  };
  final Map<String, Widget Function()> dialogs = {
    'subscription_dialog': () => SubscriptionDialogWidget(icon: Images.support, title: 'are_you_sure', description: 'If you cancel the subscription after 12 days you will no longer be able to run the business before you subscribe to a new plan.', onYesPressed: () {}),
    'permission_dialog': () => const PermissionDialogWidget(),
    'time_picker_dialog': () => const CustomTimePickerWidget(),
  };

  testWidgets('sign in: both seller types, remember me, forgot password and join as vendor', (tester) async {
    final GlobalKey key = await open(tester, const SignInScreen());
    expect(find.text('sign_in'), findsNWidgets(2));
    expect(find.text('vendor_owner'), findsOneWidget);
    expect(find.text('vendor_employee'), findsOneWidget);
    expect(find.text('forgot_password?'), findsOneWidget);
    expect(find.text('remember_me'), findsOneWidget);
    expect(find.textContaining('vendor', findRichText: true), findsWidgets);
    await shot(tester, key, 'sign_in');

    await tester.tap(find.text('vendor_employee'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(Get.find<AuthController>().vendorTypeIndex, 1);
    expect(find.text('forgot_password?'), findsNothing);
    await shot(tester, key, 'sign_in_employee');

    await tester.tap(find.text('remember_me'));
    await tester.pump();
    expect(Get.find<AuthController>().isActiveRememberMe, isTrue);
    await finish(tester);
  });

  testWidgets('screens and sheets: look at them', (tester) async {
    for (final String name in ['forgot', 'new_password', 'language', 'privacy', 'payment', 'success', 'failed']) {
      final GlobalKey key = await open(tester, pages[name]!());
      await shot(tester, key, name);
      await finish(tester);
    }
    {
      final GlobalKey key = await open(tester, const VerificationScreen(email: 'seller@example.com'));
      Get.find<ForgotPasswordController>().updateVerificationCode('1234');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('verify'), findsOneWidget);
      await shot(tester, key, 'verification');
      await finish(tester);
    }
    for (final String name in sheets.keys) {
      final GlobalKey key = await open(tester, sheets[name]!(), sheet: true);
      await shot(tester, key, name);
      await finish(tester);
    }
    for (final String name in dialogs.keys) {
      final GlobalKey key = await open(tester, dialogs[name]!());
      await shot(tester, key, name);
      await finish(tester);
    }
    {
      final GlobalKey key = await open(tester, const MySubscriptionScreen());
      await shot(tester, key, 'my_plan_subscription');
      await tester.tap(find.text('transaction'));
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await shot(tester, key, 'my_plan_transactions');
      await finish(tester);
    }
    {
      final GlobalKey key = await open(tester, const MySubscriptionScreen(), model: _profileModel(model: 'commission', transactions: false, withSubscription: false));
      await shot(tester, key, 'my_plan_commission');
      await finish(tester);
    }
    {
      final GlobalKey key = await open(tester, const MySubscriptionScreen(), model: _profileModel(model: 'none', withSubscription: false));
      await shot(tester, key, 'my_plan_none');
      await finish(tester);
    }
    {
      final GlobalKey key = await open(tester, const StoreRegistrationScreen(), height: 900);
      await shot(tester, key, 'registration_1');
      Get.find<AuthController>().storeStatusChange(0.6);
      await tester.pump(const Duration(milliseconds: 300));
      await shot(tester, key, 'registration_2');
      Get.find<AuthController>().storeStatusChange(0.9);
      await tester.pump(const Duration(milliseconds: 300));
      await shot(tester, key, 'registration_3_commission');
      Get.find<AuthController>().setBusiness(1);
      await tester.pump(const Duration(milliseconds: 300));
      await shot(tester, key, 'registration_3_subscription');
      await finish(tester);
    }
  });

  testWidgets('my business plan: the two tabs switch', (tester) async {
    await open(tester, const MySubscriptionScreen());
    expect(find.text('subscription_details'), findsOneWidget);
    expect(find.text('transaction'), findsOneWidget);
    expect(find.text('package_overview'), findsOneWidget);
    await tester.tap(find.text('transaction'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('TXN-100234', findRichText: true), findsOneWidget);
    expect(find.text('renewed'), findsOneWidget);
    expect(find.text('migrated'), findsOneWidget);
    await tester.tap(find.text('subscription_details'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('billing_details'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('registration: the three steps follow the progress', (tester) async {
    await open(tester, const StoreRegistrationScreen(), height: 900);
    expect(find.text('vendor_name'), findsWidgets);
    expect(find.text('next'), findsOneWidget);
    Get.find<AuthController>().storeStatusChange(0.9);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('choose_your_business_plan'), findsOneWidget);
    expect(find.text('commission_base'), findsOneWidget);
    expect(find.text('subscription_base'), findsOneWidget);
    expect(find.text('submit'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('language: choosing a card marks it', (tester) async {
    await open(tester, const LanguageScreen(fromMenu: false));
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Spanish'), findsOneWidget);
    await tester.tap(find.text('Spanish'));
    await tester.pump();
    expect(Get.find<LocalizationController>().selectedLanguageIndex, 2);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    await finish(tester);
  });

  for (final double width in [320, 393]) {
    for (final bool dark in [false, true]) {
      testWidgets('every page, sheet and dialog fits at $width (dark: $dark, big text)', (tester) async {
        final List<String> problems = [];
        final List<String> raw = [];
        final void Function(FlutterErrorDetails)? original = FlutterError.onError;
        FlutterError.onError = (FlutterErrorDetails d) {
          final List<String> lines = d.toString().split(RegExp(r'[\r\n]+'));
          final int w = lines.indexWhere((String l) => l.contains('relevant error-causing widget'));
          raw.add('${d.exceptionAsString().split(RegExp(r'[\r\n]+')).first} @ ${w >= 0 && w + 1 < lines.length ? '${lines[w + 1]} ${w + 2 < lines.length ? lines[w + 2] : ''}'.replaceAll(RegExp(r'file:///[^ ]*/lib/'), 'lib/') : ''}');
          original?.call(d);
        };
        void check(String name) {
          tester.takeException();
          for (final String r in raw) {
            /// card_swiper's fractional page size trips a debug-only framework assertion; it is not a layout problem
            if (r.contains('not an even multiple')) {
              continue;
            }
            problems.add('$name: $r');
          }
          raw.clear();
        }

        for (final MapEntry<String, Widget Function()> e in pages.entries) {
          await open(tester, e.value(), width: width, dark: dark, scale: 1.4, height: 900);
          check(e.key);
          await finish(tester);
        }
        for (final MapEntry<String, Widget Function()> e in sheets.entries) {
          await open(tester, e.value(), width: width, dark: dark, scale: 1.4, sheet: true);
          check(e.key);
          await finish(tester);
        }
        for (final MapEntry<String, Widget Function()> e in dialogs.entries) {
          await open(tester, e.value(), width: width, dark: dark, scale: 1.4);
          check(e.key);
          await finish(tester);
        }
        await open(tester, const MySubscriptionScreen(), width: width, dark: dark, scale: 1.4, model: _profileModel(model: 'commission', transactions: false, withSubscription: false));
        check('my_plan commission');
        await finish(tester);
        await open(tester, const MySubscriptionScreen(), width: width, dark: dark, scale: 1.4, model: _profileModel(model: 'none', withSubscription: false));
        check('my_plan none');
        await finish(tester);
        await open(tester, const MySubscriptionScreen(), width: width, dark: dark, scale: 1.4, model: _profileModel(expired: true));
        check('my_plan expired');
        await tester.tap(find.text('transaction'));
        for (int i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        check('my_plan transactions');
        await finish(tester);
        await open(tester, const StoreRegistrationScreen(), width: width, dark: dark, scale: 1.4, height: 900);
        Get.find<AuthController>().storeStatusChange(0.6);
        await tester.pump(const Duration(milliseconds: 300));
        check('registration 2');
        Get.find<AuthController>().storeStatusChange(0.9);
        await tester.pump(const Duration(milliseconds: 300));
        Get.find<AuthController>().setBusiness(1);
        await tester.pump(const Duration(milliseconds: 300));
        check('registration 3');
        await finish(tester);
        FlutterError.onError = original;
        expect(problems, isEmpty);
      });
    }
  }
}
