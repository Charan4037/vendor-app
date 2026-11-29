import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as config;
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/order/screens/order_history_screen.dart';
import 'package:sixam_mart_store/features/order/widgets/orders_page_widgets.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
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

OrderModel _order(int id, String status, {bool campaign = false}) => OrderModel(
      id: id, orderAmount: 100 + id.toDouble(), createdAt: '2026-11-27T02:58:00.000000Z', detailsCount: 2, orderStatus: status, orderType: 'take_away',
      paymentMethod: 'cash_on_delivery', moduleType: 'food', itemCampaign: campaign ? 1 : 0,
    );

class _Service implements OrderServiceInterface {
  final List<OrderModel> running = [_order(1, 'pending', campaign: true), _order(2, 'pending'), _order(3, 'confirmed')];
  int runningCalls = 0;
  int historyCalls = 0;
  @override
  Future<List<OrderModel>?> getCurrentOrders() async {
    runningCalls++;
    return List<OrderModel>.of(running);
  }
  @override
  Future<PaginatedOrderModel?> getPaginatedOrderList(int offset, String status) async {
    historyCalls++;
    return PaginatedOrderModel(totalSize: 2, limit: '10', offset: '1', orders: [_order(11, 'delivered'), _order(12, 'delivered')]);
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  @override
  ProfileModel? get profileModel => ProfileModel(stores: Store(selfDeliverySystem: 1), todaysOrderCount: 0, thisWeekOrderCount: 1, thisMonthOrderCount: 3);
  @override
  ModulePermissionModel? get modulePermission => ModulePermissionModel(order: true);
  int profileCalls = 0;
  @override
  Future<void> getProfile() async {
    profileCalls++;
  }
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  @override
  config.ConfigModel? get configModel => config.ConfigModel(
        currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 0, orderConfirmationModel: 'restaurant',
        moduleConfig: config.ModuleConfig(module: config.Module(showRestaurantText: true)),
      );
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

  late _Service service;

  Future<GlobalKey> open(WidgetTester tester, {bool dark = false, double width = 393, double height = 800, double scale = 1}) async {
    Get.reset();
    service = _Service();
    Get.put<SplashController>(_Splash());
    Get.put<ProfileController>(_Profile());
    Get.put<OrderController>(OrderController(orderServiceInterface: service));
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: key,
      child: MediaQuery(
        data: MediaQueryData(size: Size(width, height), textScaler: TextScaler.linear(scale)),
        child: GetMaterialApp(theme: dark ? dark_theme.dark : light_theme.light, home: const OrderHistoryScreen()),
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
      File('C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/orders_$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('no coloured tab pills in the header; the two tabs are a light switch in the page', (tester) async {
    final GlobalKey key = await open(tester);
    expect(find.byType(TabBar), findsNothing);
    expect(find.byType(TabBarView), findsNothing);
    expect(find.byType(OrdersTabSwitch), findsOneWidget);
    expect(find.text('running_order'), findsOneWidget);    // (the English text is "Running Orders")
    expect(find.text('order_history'), findsOneWidget);
    expect(find.text('3'), findsWidgets);                       // three orders in progress, shown on the running tab
    await shot(tester, key, 'running');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tapping the history tab shows the order counts and the filters, and back again', (tester) async {
    final GlobalKey key = await open(tester);
    await tester.tap(find.text('order_history'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('this_week'), findsOneWidget);
    expect(find.text('this_month'), findsOneWidget);
    expect(find.text('delivered'), findsWidgets);
    await shot(tester, key, 'history');

    await tester.tap(find.text('running_order'));
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('campaign_orders_only'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('swiping sideways does NOT change the tab any more', (tester) async {
    await open(tester);
    await tester.fling(find.byType(CustomScrollView), const Offset(-300, 0), 1200);
    for (int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('campaign_orders_only'), findsOneWidget);     // still on the running orders
    expect(find.text('this_month'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('nothing sticks to the top: the tab switch and the status chips scroll away with the orders', (tester) async {
    // make the page tall enough to scroll: many running orders
    await open(tester, height: 600);
    final OrderController c = Get.find<OrderController>();
    for (int i = 10; i < 16; i++) { service.running.add(_order(i, 'pending')); }
    await c.getCurrentOrders();
    for (int i = 0; i < 4; i++) { await tester.pump(const Duration(milliseconds: 100)); }

    final double switchY0 = tester.getTopLeft(find.byType(OrdersTabSwitch)).dy;
    final double chipY0 = tester.getTopLeft(find.text('pending').first).dy;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(OrdersTabSwitch).evaluate().isEmpty || tester.getTopLeft(find.byType(OrdersTabSwitch)).dy < switchY0 - 100, isTrue);
    expect(find.text('pending').evaluate().isEmpty || tester.getTopLeft(find.text('pending').first).dy < chipY0 - 100, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pull down refreshes the running orders', (tester) async {
    await open(tester);
    final int before = service.runningCalls;
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
    for (int i = 0; i < 12; i++) { await tester.pump(const Duration(milliseconds: 150)); }
    expect(service.runningCalls, greaterThan(before));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pull down refreshes the order history too, and the list stays on screen meanwhile', (tester) async {
    await open(tester);
    await tester.tap(find.text('order_history'));
    for (int i = 0; i < 6; i++) { await tester.pump(const Duration(milliseconds: 100)); }
    expect(find.text('order #11'), findsOneWidget);
    final int before = service.historyCalls;

    await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('order #11'), findsOneWidget);                 // no blink: the old list is still there
    for (int i = 0; i < 12; i++) { await tester.pump(const Duration(milliseconds: 150)); }
    expect(service.historyCalls, greaterThan(before));
    expect(find.text('order #11'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pull down works even when there are no orders at all', (tester) async {
    await open(tester);
    service.running.clear();
    await Get.find<OrderController>().getCurrentOrders();
    for (int i = 0; i < 4; i++) { await tester.pump(const Duration(milliseconds: 100)); }
    expect(find.text('no_order_found'), findsOneWidget);
    final int before = service.runningCalls;
    await tester.fling(find.byType(CustomScrollView), const Offset(0, 400), 1000);
    for (int i = 0; i < 12; i++) { await tester.pump(const Duration(milliseconds: 150)); }
    expect(service.runningCalls, greaterThan(before));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the campaign chip switches the filter on and off', (tester) async {
    await open(tester);
    expect(Get.find<OrderController>().campaignOnly, isFalse);
    await tester.tap(find.text('campaign_orders_only'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(Get.find<OrderController>().campaignOnly, isTrue);
    await tester.tap(find.text('campaign_orders_only'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(Get.find<OrderController>().campaignOnly, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  for (final double width in [320, 393, 800]) {
    for (final bool dark in [false, true]) {
      testWidgets('fits at $width (dark: $dark, big text), both tabs', (tester) async {
        await open(tester, width: width, dark: dark, scale: 1.4);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('order_history'));
        for (int i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
