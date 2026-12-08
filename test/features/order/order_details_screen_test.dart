import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/api/api_client.dart' show MultipartBody;
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as cfg show Module;
import 'package:sixam_mart_store/common/models/response_model.dart';
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/update_status_body_model.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/order/screens/order_details_screen.dart';
import 'package:sixam_mart_store/features/order/widgets/live_countdown_widget.dart' show overdueRed;
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' hide Module;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart' show Item;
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

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  @override
  ProfileModel? get profileModel => ProfileModel(stores: Store(selfDeliverySystem: 1, canEditOrder: true));
  @override
  ModulePermissionModel? get modulePermission => ModulePermissionModel(chat: true, storeSetup: true);
  @override
  Future<void> getProfile() async {}
}

class _Splash extends SplashController {
  _Splash({this.cancelAllowed = true}) : super(splashServiceInterface: _SplashService());
  final bool cancelAllowed;
  @override
  cfg.Module getModuleConfig(String? moduleType) => cfg.Module(addOn: true, newVariation: _kitchenMode, unit: false, vegNonVeg: true, showRestaurantText: true);
  @override
  ConfigModel? get configModel => ConfigModel(
        currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2, orderConfirmationModel: 'restaurant',
        canceledByStore: cancelAllowed, orderDeliveryVerification: false, dmPictureUploadStatus: false, additionalChargeName: 'Service charge',
        toggleVegNonVeg: true, timeformat: '12', moduleConfig: ModuleConfig(module: Module(showRestaurantText: true, unit: false, vegNonVeg: true, addOn: true, newVariation: false)),
      );
}

/// True only in the cutlery test: kitchens that ask for a preparation time also show the Cutlery row.
bool _kitchenMode = false;

class _Server implements OrderServiceInterface {
  _Server(this.status, {this.payment = 'cash_on_delivery', this.cutlery = true});
  String status;
  final String payment;
  final bool cutlery;

  OrderModel _order() => OrderModel(
        id: 100154, orderAmount: 505, couponDiscountAmount: 20, paymentStatus: 'unpaid', orderStatus: status, totalTaxAmount: 0, paymentMethod: payment,
        orderNote: 'Please make it less spicy and add extra napkins.', orderType: 'delivery', createdAt: '2026-11-27T08:28:00.000000Z', deliveryCharge: 40,
        deliveryAddress: DeliveryAddress(
          contactPersonName: 'Aman Kumar', contactPersonNumber: '+919638569809', address: 'RR7V+HR6, Bailhongal, Karnataka 591102, India',
          house: '12', floor: '2nd', streetNumber: 'Temple Road',
        ),
        scheduled: 0, storeDiscountAmount: 30, detailsCount: 3, moduleType: 'food', prescriptionOrder: false,
        customer: Customer(id: 5, fName: 'Aman', lName: 'Kumar', phone: '+919638569809'), dmTips: 10, taxStatus: true, cutlery: cutlery,
        unavailableItemNote: 'Replace with similar item if unavailable', deliveryInstruction: 'Ring the bell twice',
        payments: payment == 'partial_payment' ? [Payments(amount: 100, paymentMethod: 'wallet', paymentStatus: 'paid'), Payments(amount: 405, paymentMethod: 'cash_on_delivery', paymentStatus: 'unpaid')] : [],
        additionalCharge: 5, isGuest: false, flashAdminDiscountAmount: 0, flashStoreDiscountAmount: 0, extraPackagingAmount: 8, referrerBonusAmount: 0,
        edited: true, confirmed: status == 'pending' ? null : '2026-11-27T08:30:00.000000Z', processing: '2026-11-27T08:35:00.000000Z', processingTime: 25,
        eta: Eta(overdue: true, text: '24 - 1790 min', fromAt: '2026-11-28T12:04:00+00:00', toAt: DateTime.now().toUtc().toIso8601String()),
      );

  @override
  Future<OrderModel?> getOrderWithId(int orderId) async => _order();

  @override
  Future<List<OrderDetailsModel>?> getOrderDetails(int orderID) async => [
        OrderDetailsModel(itemDetails: Item(name: 'Chicken Dum Biryani', veg: 0), quantity: 2, price: 180, addOns: [AddOn(name: 'Raita', quantity: 1, price: 20)], variation: [], foodVariation: [], totalAddOnPrice: 20),
        OrderDetailsModel(itemDetails: Item(name: 'Paneer Butter Masala with a long name that wraps', veg: 1), quantity: 1, price: 220, addOns: [], variation: [], foodVariation: [], totalAddOnPrice: 0),
        OrderDetailsModel(itemDetails: Item(name: 'Butter Naan', veg: 1), quantity: 4, price: 35, addOns: [], variation: [], foodVariation: [], totalAddOnPrice: 0),
      ];

  @override
  Future<ResponseModel> updateOrderStatus(UpdateStatusBodyModel body, List<MultipartBody> proof) async {
    status = body.status ?? status;
    return ResponseModel(true, 'updated');
  }

  @override
  List<MultipartBody> processMultipartData(List<dynamic> picked) => [];

  @override
  Future<List<OrderModel>?> getCurrentOrders() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() async {
    /// the picture cache asks the phone for a folder; any folder will do here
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

  Future<void> show(WidgetTester tester, String status, {bool dark = false, double width = 393, double height = 1500, bool cancelAllowed = true, String payment = 'cash_on_delivery', String? shot, double? textScale, bool cutlery = true, void Function()? check}) async {
    Get.reset();
    final _Server server = _Server(status, payment: payment, cutlery: cutlery);
    Get.put<OrderController>(OrderController(orderServiceInterface: server));
    Get.put<ProfileController>(_Profile());
    Get.put<SplashController>(_Splash(cancelAllowed: cancelAllowed));

    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: key,
      child: MediaQuery(
        data: MediaQueryData(size: Size(width, height), textScaler: TextScaler.linear(textScale ?? 1)),
        child: GetMaterialApp(
          theme: dark ? dark_theme.dark : light_theme.light,
          home: const OrderDetailsScreen(orderId: 100154, isRunningOrder: true),
        ),
      ),
    ));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    check?.call();

    if (shot != null) {
      await tester.runAsync(() async {
        final RenderRepaintBoundary b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final ui.Image img = await b.toImage(pixelRatio: 2);
        final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
        File('C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/order_$shot.png').writeAsBytesSync(data!.buffer.asUint8List());
      });
    }
    await tester.pumpWidget(const SizedBox());   // leave the screen (stops its refresh timer)
  }

  Color cutleryWord(WidgetTester t) => t.widget<Text>(find.descendant(of: find.byKey(const ValueKey('cutlery_value')), matching: find.byType(Text))).style!.color!;

  testWidgets('cutlery "Yes" is a green box (like the Home delivery box)', (tester) async {
    _kitchenMode = true;
    addTearDown(() => _kitchenMode = false);
    await show(tester, 'pending', shot: 'cutlery_yes', check: () {
      expect(find.descendant(of: find.byKey(const ValueKey('cutlery_value')), matching: find.text('yes')), findsOneWidget);
      expect(cutleryWord(tester), const Color(0xFF1F7A45));
    });
  });

  testWidgets('cutlery "No" is a red box', (tester) async {
    _kitchenMode = true;
    addTearDown(() => _kitchenMode = false);
    await show(tester, 'pending', cutlery: false, shot: 'cutlery_no', check: () {
      expect(find.descendant(of: find.byKey(const ValueKey('cutlery_value')), matching: find.text('no')), findsOneWidget);
      expect(cutleryWord(tester), const Color(0xFFB42318));
    });
  });

  testWidgets('an overdue order: the header row and the Deliver by row are red', (tester) async {
    await show(tester, 'pending', check: () {
      expect(find.byKey(const ValueKey('overdue_banner')), findsOneWidget);
      expect(tester.widget<Text>(find.textContaining('overdue_was_due')).style!.color, overdueRed);
    });
  });

  testWidgets('pending, with Cancel allowed', (tester) async {
    await show(tester, 'pending', shot: 'pending');
  });

  testWidgets('bill picture', (tester) async {
    await show(tester, 'pending', height: 2500, shot: 'bill');
  });

  testWidgets('cooking (processing)', (tester) async {
    await show(tester, 'processing', shot: 'processing');
  });

  testWidgets('confirmed in dark mode', (tester) async {
    await show(tester, 'confirmed', dark: true, shot: 'confirmed_dark');
  });

  testWidgets('handover (ready) on a small phone with big text', (tester) async {
    await show(tester, 'handover', width: 320, textScale: 1.3, shot: 'handover_small');
    expect(tester.takeException(), isNull);
  });

  testWidgets('swiping on a confirmed order moves the page to the next step at once, without a refresh', (tester) async {
    Get.reset();
    final _Server server = _Server('confirmed');
    Get.put<OrderController>(OrderController(orderServiceInterface: server));
    Get.put<ProfileController>(_Profile());
    Get.put<SplashController>(_Splash());
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(GetMaterialApp(theme: light_theme.light, home: const OrderDetailsScreen(orderId: 100154, isRunningOrder: true)));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('swipe_to_cooking'), findsOneWidget);
    expect(find.text('confirmed'), findsOneWidget);                  // the status pill

    final Finder handle = find.byIcon(Icons.keyboard_double_arrow_right_rounded).last;
    final TestGesture gesture = await tester.startGesture(tester.getCenter(handle));
    for (int i = 0; i < 20; i++) {
      await gesture.moveBy(const Offset(18, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    /// no 10 second timer, no pull-to-refresh: the page already shows the new step
    expect(find.text('processing'), findsOneWidget);
    expect(find.text('swipe_if_ready_for_handover'), findsOneWidget);
    expect(find.text('swipe_to_cooking'), findsNothing);

    /// the "status updated" message comes and goes
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Cancel is a card at the end of the page, not next to the swipe button; the customer instructions are highlighted at the top', (tester) async {
    Get.reset();
    Get.put<OrderController>(OrderController(orderServiceInterface: _Server('pending')));
    Get.put<ProfileController>(_Profile());
    Get.put<SplashController>(_Splash());
    tester.view.physicalSize = const Size(393, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(GetMaterialApp(theme: light_theme.light, home: const OrderDetailsScreen(orderId: 100154, isRunningOrder: true)));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    /// the slider is there, and nothing to cancel beside it
    expect(find.text('swipe_to_confirm_order'), findsOneWidget);
    expect(find.text('cancel'), findsNothing);
    expect(tester.getTopLeft(find.text('cancel_order').first).dy, greaterThan(800));   // way below the first screen: it is at the very end of the page

    /// the customer's requests are on the first screen, in their own card, and no longer inside General Info
    expect(find.text('special_instructions'), findsOneWidget);
    expect(find.text('Please make it less spicy and add extra napkins.'), findsOneWidget);
    expect(find.text('Ring the bell twice'), findsOneWidget);

    /// the payment mode is in the bill (the old items / payment / total card is gone)
    expect(find.text('payment_method'), findsOneWidget);
    expect(find.text('cash_on_delivery'), findsOneWidget);
    expect(find.text('items'), findsNothing);

    /// "Order placed on", and the delivery moment with its date
    expect(find.text('order_placed_on:'), findsOneWidget);
    expect(find.text('order_date:'), findsNothing);
    expect(find.text('deliver_by:'), findsOneWidget);
    expect(find.text('28 Nov 2026, 5:34 PM'), findsOneWidget);

    await tester.dragUntilVisible(find.text('cancel_order').first, find.byType(SingleChildScrollView).first, const Offset(0, -300));
    expect(tester.getTopLeft(find.text('cancel_order').first).dy, lessThan(800));

    await tester.pumpWidget(const SizedBox());
  });

  for (final String status in ['pending', 'confirmed', 'processing', 'handover', 'picked_up', 'delivered', 'canceled']) {
    for (final double width in [320, 393, 800]) {
      testWidgets('$status fits at $width', (tester) async {
        await show(tester, status, width: width, height: 1100, payment: status == 'pending' ? 'partial_payment' : 'cash_on_delivery');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
