import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as config;
import 'package:sixam_mart_store/common/widgets/order_widget.dart';
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/home/widgets/order_button_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/order/widgets/running_order_body_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/theme/light_theme.dart';

class _FakeProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
class _FakeSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Hands out whatever running orders the test sets, like the server would.
class _FakeOrderService implements OrderServiceInterface {
  List<OrderModel> orders = [];
  @override
  Future<List<OrderModel>?> getCurrentOrders() async => List<OrderModel>.of(orders);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileController extends ProfileController {
  _FakeProfileController() : super(profileServiceInterface: _FakeProfileService());
  @override
  ProfileModel? get profileModel => ProfileModel(stores: Store(selfDeliverySystem: 1));
  @override
  ModulePermissionModel? get modulePermission => ModulePermissionModel(order: true);
}

class _FakeSplashController extends SplashController {
  _FakeSplashController() : super(splashServiceInterface: _FakeSplashService());
  @override
  config.ConfigModel? get configModel => config.ConfigModel(
    currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 0, orderConfirmationModel: 'restaurant',
    moduleConfig: config.ModuleConfig(module: config.Module(showRestaurantText: true)),
  );
}

OrderModel _order(int id, String status, {bool campaign = false}) => OrderModel(
  id: id, orderAmount: 100, createdAt: '2025-11-27T02:58:00.000000Z', detailsCount: 1, orderStatus: status, orderType: 'take_away',
  paymentMethod: 'cash_on_delivery', moduleType: 'food', itemCampaign: campaign ? 1 : 0,
);

void main() {
  late _FakeOrderService service;
  late OrderController controller;
  late WidgetTester tester;

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(GetMaterialApp(
      theme: light,
      home: const Scaffold(body: CustomScrollView(slivers: [RunningOrderBodyWidget()])),
    ));
    await tester.pump();
  }

  setUp(() {
    Get.reset();
    Get.put<SplashController>(_FakeSplashController());
    Get.put<ProfileController>(_FakeProfileController());
    service = _FakeOrderService()..orders = [
      _order(1, 'pending', campaign: true),
      _order(2, 'pending'),
      _order(3, 'pending'),
      _order(4, 'confirmed'),
      _order(5, 'confirmed', campaign: true),
    ];
    controller = Get.put<OrderController>(OrderController(orderServiceInterface: service));
  });

  /// The count shown on a tab: the number in the round bubble of the chip titled [status] (e.g. "pending" -> 3).
  int? tabCount(String status) {
    final Finder title = find.text(status);
    if(title.evaluate().isEmpty) {
      return null;
    }
    final Finder chip = find.ancestor(of: title.first, matching: find.byType(OrderButtonWidget));
    final Finder bubble = find.descendant(of: chip.first, matching: find.byType(Text)).last;
    return int.parse(tester.widget<Text>(bubble).data!);
  }

  testWidgets('the selected status tab slides to the middle of the tab list, so its neighbours stay visible', (t) async {
    tester = t;
    await controller.getCurrentOrders();
    await pumpScreen(t);

    double chipCentre(String status) {
      final Finder chip = find.ancestor(of: find.text(status).first, matching: find.byType(OrderButtonWidget));
      return t.getRect(chip.first).center.dx;
    }
    const double screenMiddle = 393 / 2;

    // 'confirmed' (2nd) sits right of the middle; choosing it slides the list so it ends up in the middle
    expect(chipCentre('confirmed'), greaterThan(screenMiddle + 40));
    await t.tap(find.text('confirmed'));
    await t.pumpAndSettle();
    expect(chipCentre('confirmed'), closeTo(screenMiddle, 25));
    expect(chipCentre('pending'), lessThan(screenMiddle));        // the tab before it is still in view on the left
    expect(chipCentre('pending'), greaterThan(0));

    // the next tab is now peeking in from the right; choosing it moves it to the middle in turn
    await t.tap(find.text('cooking'));
    await t.pumpAndSettle();
    expect(chipCentre('cooking'), closeTo(screenMiddle, 25));
    expect(chipCentre('confirmed'), lessThan(screenMiddle));
    expect(chipCentre('confirmed'), greaterThan(0));

    expect(t.takeException(), isNull);
  });

  testWidgets('tab counts follow the campaign filter, and always match the list below them', (t) async {
    tester = t;
    await controller.getCurrentOrders();
    await pumpScreen(t);

    // all orders
    expect(tabCount('pending'), 3);
    expect(tabCount('confirmed'), 2);
    expect(find.byType(OrderWidget), findsNWidgets(3));

    // campaign orders only: 1 pending, 1 confirmed - counts AND list change together
    await t.tap(find.text('campaign_orders_only'));
    await t.pump();
    expect(controller.campaignOnly, isTrue);
    expect(tabCount('pending'), 1, reason: 'tab count did not follow the campaign filter');
    expect(tabCount('confirmed'), 1);
    expect(find.byType(OrderWidget), findsNWidgets(1), reason: 'list does not match the filter');

    // switching to the Confirmed tab: its count equals what the list shows
    await t.tap(find.text('confirmed'));
    await t.pump();
    await t.pump();
    expect(find.byType(OrderWidget), findsNWidgets(tabCount('confirmed')!));

    // back to all orders
    await t.tap(find.text('campaign_orders_only'));
    await t.pump();
    await t.pump();
    expect(tabCount('pending'), 3);
    expect(tabCount('confirmed'), 2);
    expect(find.byType(OrderWidget), findsNWidgets(2));
  });

  testWidgets('a refresh keeps the filter the vendor chose, and the counts follow new orders', (t) async {
    tester = t;
    await controller.getCurrentOrders();
    await pumpScreen(t);

    await t.tap(find.text('campaign_orders_only'));
    await t.pump();
    expect(tabCount('pending'), 1);

    // a new campaign order and a new normal order arrive, then the list is refreshed (as after any status change)
    service.orders = [...service.orders, _order(6, 'pending', campaign: true), _order(7, 'pending')];
    await controller.getCurrentOrders();
    await t.pump();

    expect(controller.campaignOnly, isTrue, reason: 'a refresh must not switch the filter off');
    expect(tabCount('pending'), 2, reason: 'counts did not follow the new orders');
    expect(find.byType(OrderWidget), findsNWidgets(2));
  });

  testWidgets('"Confirmed" is not a tab of its own: it only appears while an order is sitting in it, so no order is ever hidden', (t) async {
    tester = t;
    service.orders = [_order(1, 'pending'), _order(2, 'processing')];     // nothing confirmed
    await controller.getCurrentOrders();
    await pumpScreen(t);
    Finder tab(String status) => find.descendant(of: find.byType(OrderButtonWidget), matching: find.text(status));   // a tab's title (the card's own status pill says the same word)
    expect(tab('pending'), findsOneWidget);
    expect(tab('cooking'), findsOneWidget);
    expect(tab('confirmed'), findsNothing);                             // no Confirmed tab
    expect(controller.visibleRunningTabs.map((i) => controller.runningOrders![i].status), ['pending', 'cooking', 'ready_for_handover', 'food_on_the_way']);

    // an order gets confirmed some other way (e.g. a stuck one) -> the tab shows up with it
    service.orders = [_order(1, 'pending'), _order(2, 'processing'), _order(3, 'confirmed')];
    await controller.getCurrentOrders();
    await t.pump();
    await t.pump();
    expect(tab('confirmed'), findsOneWidget);
    expect(tabCount('confirmed'), 1);
  });

  testWidgets('when the last order leaves "Confirmed" while that tab is selected, the Cooking tab is shown instead', (t) async {
    tester = t;
    service.orders = [_order(3, 'confirmed'), _order(2, 'processing')];
    await controller.getCurrentOrders();
    await pumpScreen(t);
    await t.tap(find.descendant(of: find.byType(OrderButtonWidget), matching: find.text('confirmed')));
    await t.pump();
    await t.pump();
    expect(controller.runningOrders![controller.orderIndex].status, 'confirmed');

    service.orders = [_order(3, 'processing'), _order(2, 'processing')];     // the confirmed order started cooking
    await controller.getCurrentOrders();
    await t.pump();
    await t.pump();
    expect(find.descendant(of: find.byType(OrderButtonWidget), matching: find.text('confirmed')), findsNothing);
    expect(controller.runningOrders![controller.orderIndex].status, 'cooking');
    expect(find.byType(OrderWidget), findsNWidgets(2));
  });
}
