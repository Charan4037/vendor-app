import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as cfg show Module;
import 'package:sixam_mart_store/common/widgets/order_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_cancellation_body_model.dart' as cancel_model;
import 'package:sixam_mart_store/features/order/widgets/cancellation_dialogue_widget.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_store/features/order/domain/models/update_status_body_model.dart';
import 'package:sixam_mart_store/common/models/response_model.dart';
import 'package:sixam_mart_store/api/api_client.dart' show MultipartBody;
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/order/helper/eta_helper.dart';
import 'package:sixam_mart_store/features/order/widgets/live_countdown_widget.dart' show overdueRed;
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' hide Module;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart' show FoodVariation, Item, VariationValue;
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart';
import 'package:sixam_mart_store/theme/light_theme.dart';

class _FakeProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
class _FakeSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
/// Serves the items of an order (as the details endpoint would) and counts the calls.
class _FakeOrderService implements OrderServiceInterface {
  final Map<int, List<OrderDetailsModel>> items = {};
  final List<int> detailsCalls = [];
  bool failDetails = false;

  /// The running orders the server reports (default: none).
  List<OrderModel> currentOrders = [];
  @override
  Future<List<OrderModel>?> getCurrentOrders() async => List<OrderModel>.of(currentOrders);

  /// The reasons the cancellation dialog lists.
  List<String> cancelReasons = ['Problem'];
  @override
  Future<cancel_model.OrderCancellationBodyModel?> getCancelReasons() async =>
      cancel_model.OrderCancellationBodyModel(data: cancelReasons.map((reason) => cancel_model.Data(reason: reason)).toList());

  /// Every status change the app sends: (status, preparation time). `statusResults` says whether each call succeeds (default: yes).
  final List<({String? status, String? time})> statusCalls = [];
  final List<bool> statusResults = [];

  void reset() {
    items.clear();
    detailsCalls.clear();
    failDetails = false;
    statusCalls.clear();
    statusResults.clear();
    cancelReasons = ['Problem'];
    currentOrders = [];
  }

  @override
  Future<ResponseModel> updateOrderStatus(UpdateStatusBodyModel updateStatusBody, List<MultipartBody> proofAttachment) async {
    statusCalls.add((status: updateStatusBody.status, time: updateStatusBody.processingTime));
    final bool ok = statusResults.isEmpty ? true : statusResults.removeAt(0);
    return ResponseModel(ok, ok ? 'status updated' : 'could not update');
  }

  @override
  Future<List<OrderDetailsModel>?> getOrderDetails(int orderID) async {
    detailsCalls.add(orderID);
    if(failDetails) {
      throw Exception('offline');
    }
    return items[orderID];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _FakeOrderService _orderService = _FakeOrderService();

OrderDetailsModel _line(String name, int quantity, double price, {List<AddOn>? addOns, List<FoodVariation>? foodVariation}) => OrderDetailsModel(
  itemDetails: Item(name: name), quantity: quantity, price: price, addOns: addOns ?? [], variation: [], foodVariation: foodVariation ?? [], totalAddOnPrice: 0,
);

class _FakeProfileController extends ProfileController {
  _FakeProfileController({required this.selfDelivery}) : super(profileServiceInterface: _FakeProfileService());
  final bool selfDelivery;
  @override
  ProfileModel? get profileModel => ProfileModel(stores: Store(selfDeliverySystem: selfDelivery ? 1 : 0));
  @override
  Future<void> getProfile() async {}
}

class _FakeSplashController extends SplashController {
  _FakeSplashController({this.cancelAllowed = true}) : super(splashServiceInterface: _FakeSplashService());
  final bool cancelAllowed;
  @override
  cfg.Module getModuleConfig(String? moduleType) => cfg.Module()..newVariation = moduleType == 'food';
  @override
  ConfigModel? get configModel => ConfigModel(
    currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2,
    orderConfirmationModel: 'restaurant', canceledByStore: cancelAllowed, orderDeliveryVerification: false,
    moduleConfig: ModuleConfig(module: Module(showRestaurantText: true)),
  );
}

class _FakeOrderController extends OrderController {
  _FakeOrderController() : super(orderServiceInterface: _orderService);
}

OrderModel _order(String status, {String type = 'delivery', String payment = 'digital_payment'}) => OrderModel(
  id: 100137, orderAmount: 100, createdAt: '2026-11-20T10:00:00.000000Z', detailsCount: 1,
  orderStatus: status, orderType: type, paymentMethod: payment, moduleType: 'food',
);

Future<void> _pump(WidgetTester tester, OrderModel order, {bool dark = false, Size size = const Size(393, 852), double textScale = 1}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(GetMaterialApp(
    theme: dark ? dark_() : light,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
    home: Scaffold(body: SingleChildScrollView(
      padding: const EdgeInsets.all(15),
      child: OrderWidget(orderModel: order, hasDivider: false, isRunning: true, showActions: true),
    )),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

/// A status change shows a snackbar; let it come and go so no animation is left running when the test ends.
Future<void> _letSnackbarGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

ThemeData dark_() => dark;

/// The existing ConfirmationDialogWidget looks up six unrelated controllers (delivery, store,
/// campaign, banner, auth, booking). They are not set up here, so drawing it would fail for
/// reasons that have nothing to do with the card. The test only needs to know a dialog was
/// opened by the tap, which is known as soon as its route is pushed.
bool _dialogWasOpened() => Get.isDialogOpen ?? false;

void main() {
  setUp(() {
    _orderService.reset();
    Get.reset();
    Get.put<OrderController>(_FakeOrderController());
    Get.put<ProfileController>(_FakeProfileController(selfDelivery: true));
    Get.put<SplashController>(_FakeSplashController());
  });

  group('cards fit on every size, status, theme', () {
    for (final String status in ['pending', 'confirmed', 'processing', 'handover', 'picked_up', 'delivered', 'canceled']) {
      for (final Size size in const [Size(320, 568), Size(393, 852), Size(1280, 800)]) {
        for (final bool dark in [false, true]) {
          testWidgets('$status ${size.width.toInt()} dark=$dark (text x1.5)', (tester) async {
            await _pump(tester, _order(status, payment: 'cash_on_delivery'), dark: dark, size: size, textScale: 1.5);
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });

  group('the card says what everything is', () {
    testWidgets('title, status, placed date, order type, "Deliver by" (a real date and time), payment and total', (tester) async {
      final OrderModel order = _order('pending', payment: 'cash_on_delivery');
      final DateTime promised = DateTime.now().toUtc().add(const Duration(minutes: 20));
      order.eta = Eta(overdue: false, fromAt: promised.subtract(const Duration(minutes: 5)).toIso8601String(), toAt: promised.toIso8601String(), text: '24 - 29 min');
      await _pump(tester, order);
      expect(find.text('order #100137'), findsOneWidget);
      expect(find.text('pending'), findsOneWidget);                              // the status pill
      expect(find.textContaining('home_delivery'), findsOneWidget);              // "Placed 20 Nov 2026, 3:30 PM . Home delivery"
      expect(find.textContaining('placed 20 Nov 2026'), findsOneWidget);         // the real date, never "yesterday"
      expect(find.textContaining('deliver_by'), findsOneWidget);                 // "Deliver by today, 8:57 AM"
      expect(find.textContaining(' min'), findsNothing);                         // never a bare minutes range
      expect(find.text('cash_on_delivery'), findsOneWidget);                     // how it is paid, under "Total . N items"
      expect(find.textContaining('total'), findsOneWidget);
    });

    testWidgets('a late order says "Overdue - was due <date and time>", not the server\'s "24 - 1790 min"', (tester) async {
      final OrderModel order = _order('pending');
      order.eta = Eta(overdue: true, min: 24, max: 1790, text: '24 - 1790 min', window: '03:22:am - 08:48:am',
        fromAt: '2026-11-27T03:22:28+00:00', toAt: DateTime.now().toUtc().toIso8601String());
      await _pump(tester, order);
      expect(find.textContaining('overdue_was_due'), findsOneWidget);
      expect(find.textContaining('1790'), findsNothing);
      expect(find.textContaining('deliver_by'), findsNothing);
      /// the whole row is red: a warning icon and bold red words in a soft red pill
      expect(find.byKey(const ValueKey('overdue_100137')), findsOneWidget);
      expect(tester.widget<Text>(find.textContaining('overdue_was_due')).style!.color, overdueRed);
      expect(tester.widget<Icon>(find.descendant(of: find.byKey(const ValueKey('overdue_100137')), matching: find.byType(Icon))).color, overdueRed);
    });

    testWidgets('an order that is not late has no red banner', (tester) async {
      final OrderModel order = _order('pending');
      order.eta = Eta(overdue: false, fromAt: '2026-11-27T03:22:28+00:00', toAt: DateTime.now().toUtc().add(const Duration(hours: 1)).toIso8601String());
      await _pump(tester, order);
      expect(find.byKey(const ValueKey('overdue_100137')), findsNothing);
      expect(find.textContaining('deliver_by'), findsOneWidget);
    });

    testWidgets('no times from the server: no delivery line at all', (tester) async {
      await _pump(tester, _order('pending'));
      expect(find.textContaining('deliver_by'), findsNothing);
      expect(find.textContaining('overdue_was_due'), findsNothing);
    });

    testWidgets('digital payment / wallet are named under the total', (tester) async {
      await _pump(tester, _order('pending', payment: 'digital_payment'));
      expect(find.text('digital_payment'), findsOneWidget);
      await _pump(tester, _order('pending', payment: 'wallet'));
      expect(find.text('wallet_payment'), findsOneWidget);
    });

    testWidgets('no delivery window (e.g. take away): no "Deliver by" line', (tester) async {
      await _pump(tester, _order('pending', type: 'take_away'));
      expect(find.textContaining('deliver_by'), findsNothing);
      expect(find.textContaining('take_away'), findsOneWidget);
    });

    testWidgets('every status shows its own name in the pill', (tester) async {
      for(final String status in ['confirmed', 'processing', 'handover', 'picked_up', 'delivered', 'canceled']) {
        await _pump(tester, _order(status));
        expect(find.text(status == 'picked_up' ? 'item on_the_way' : status), findsOneWidget, reason: status);
      }
    });

    testWidgets('while cooking with a preparation time, the clock line says how long is left', (tester) async {
      final OrderModel order = _order('processing')..processing = DateTime.now().toUtc().toIso8601String()..processingTime = 30;
      await _pump(tester, order);
      expect(find.textContaining('ready_in_time'), findsOneWidget);   // the live "Ready in mm:ss" line
      expect(find.textContaining('deliver_by'), findsNothing);
    });

    test('server times are UTC (with or without a zone) and are shown in the phone\'s own time zone', () {
      expect(EtaHelper.parseServerTime('2026-11-27 02:58:28'), DateTime.utc(2026, 11, 27, 2, 58, 28).toLocal());
      expect(EtaHelper.parseServerTime('2026-11-27T03:22:28+00:00'), DateTime.utc(2026, 11, 27, 3, 22, 28).toLocal());
      expect(EtaHelper.parseServerTime('2026-11-27T08:52:28+05:30'), DateTime.utc(2026, 11, 27, 3, 22, 28).toLocal());
      expect(EtaHelper.parseServerTime('2026-11-27T03:22:28.000000Z'), DateTime.utc(2026, 11, 27, 3, 22, 28).toLocal());
      expect(EtaHelper.parseServerTime(null), isNull);
      expect(EtaHelper.parseServerTime('not a date'), isNull);
    });

    test('delivery moment: the promised time when on time; the time it was due when late; nothing when unknown', () {
      final DateTime now = DateTime.utc(2026, 11, 27, 4, 0).toLocal();
      OrderModel withEta(Eta eta, {String status = 'pending', String type = 'delivery'}) => _order(status, type: type)..eta = eta;
      const String from = '2026-11-27T03:22:28+00:00';
      const String to = '2026-11-27T04:27:28+00:00';
      final DateTime fromAt = DateTime.utc(2026, 11, 27, 3, 22, 28).toLocal();
      final DateTime toAt = DateTime.utc(2026, 11, 27, 4, 27, 28).toLocal();

      // on time -> the latest promised time
      expect(EtaHelper.deliveryMoment(withEta(Eta(overdue: false, fromAt: from, toAt: to)), now: now), (at: toAt, overdue: false));
      // the server says late -> the time it was due (its own "to" is just "now" then)
      expect(EtaHelper.deliveryMoment(withEta(Eta(overdue: true, fromAt: from, toAt: '2026-11-28T08:49:21+00:00', text: '24 - 1790 min')), now: now), (at: fromAt, overdue: true));
      // the server did not say late, but the promised time has already passed
      expect(EtaHelper.deliveryMoment(withEta(Eta(overdue: false, fromAt: from, toAt: to)), now: DateTime.utc(2026, 11, 27, 6, 0).toLocal()), (at: toAt, overdue: true));
      // nothing to show
      expect(EtaHelper.deliveryMoment(_order('pending'), now: now), isNull);                                          // no estimate
      expect(EtaHelper.deliveryMoment(withEta(Eta(overdue: false, fromAt: from, toAt: to), type: 'take_away'), now: now), isNull);
      expect(EtaHelper.deliveryMoment(withEta(Eta(overdue: false, fromAt: from, toAt: to), status: 'delivered'), now: now), isNull);
      expect(EtaHelper.deliveryMoment(withEta(Eta(overdue: true, toAt: to)), now: now), isNull);                       // late but no due time
    });

    test('delivery moment text: today / tomorrow / the date, and a past moment always gets its date', () {
      final DateTime now = DateTime(2026, 11, 27, 20, 0);
      expect(OrderWidget.momentText(DateTime(2026, 11, 27, 22, 30), now: now), 'today, 10:30 PM');
      expect(OrderWidget.momentText(DateTime(2026, 11, 28, 8, 57), now: now), 'tomorrow, 8:57 AM');
      expect(OrderWidget.momentText(DateTime(2026, 12, 2, 9, 5), now: now), '2 Dec, 9:05 AM');
      expect(OrderWidget.momentText(DateTime(2027, 1, 3, 9, 5), now: now), '3 Jan 2027, 9:05 AM');
      expect(OrderWidget.momentText(DateTime(2026, 11, 27, 8, 52), now: now, pastMoment: true), '27 Nov, 8:52 AM');
    });

    test('the placed line shows the real date and time (UTC from the server, shown in the phone\'s time zone)', () {
      String expected(DateTime utc) => 'placed ${DateFormat('d MMM yyyy, h:mm a').format(utc.toLocal())}';
      expect(OrderWidget.placedText('2026-11-27 02:58:28'), expected(DateTime.utc(2026, 11, 27, 2, 58, 28)));
      expect(OrderWidget.placedText('2026-11-20T15:59:04.000000Z'), expected(DateTime.utc(2026, 11, 20, 15, 59, 4)));
      expect(OrderWidget.placedText('2025-12-31T23:05:00+00:00'), expected(DateTime.utc(2025, 12, 31, 23, 5)));
    });

    test('minutes left to cook: started + preparation time - now; unknown when either is missing', () {
      final DateTime now = DateTime.utc(2026, 11, 27, 3, 0);
      OrderModel cooking({String? started = '2026-11-27T02:58:00.000000Z', int? prep = 20, String status = 'processing'}) =>
          _order(status)..processing = started..processingTime = prep;
      expect(OrderWidget.minutesToReady(cooking(), now: now), 18);
      expect(OrderWidget.minutesToReady(cooking(started: '2026-11-27 02:58:00'), now: now), 18);   // no zone = server time (UTC)
      expect(OrderWidget.minutesToReady(cooking(prep: 1), now: now), lessThanOrEqualTo(0));        // time has passed
      expect(OrderWidget.minutesToReady(cooking(prep: null), now: now), isNull);
      expect(OrderWidget.minutesToReady(cooking(started: null), now: now), isNull);
      expect(OrderWidget.minutesToReady(cooking(status: 'pending'), now: now), isNull);
    });
  });

  group('the items on the card', () {
    List<OrderDetailsModel> fiveLines() => [
      _line('Chicken Dum Biryani', 1, 180),
      _line('Chicken 65', 1, 140),
      _line('Butter Naan', 2, 30),
      _line('Paneer Tikka', 1, 160),
      _line('Gulab Jamun', 2, 50),
    ];

    testWidgets('the first THREE items are shown, with quantity badge, "qty x price" and line price; the rest sit behind "+N more items"', (tester) async {
      _orderService.items[100137] = fiveLines();
      await _pump(tester, _order('pending'), size: const Size(393, 1200));

      expect(find.text('Chicken Dum Biryani'), findsOneWidget);
      expect(find.text('Chicken 65'), findsOneWidget);
      expect(find.text('Butter Naan'), findsOneWidget);
      expect(find.text('Paneer Tikka'), findsNothing);
      expect(find.text('Gulab Jamun'), findsNothing);
      expect(find.text('more_items_count'), findsOneWidget);
      expect(find.text('Paneer Tikka, Gulab Jamun'), findsOneWidget);           // the folded names under "+2 more items"

      expect(find.text('1 × ₹ 180.00'), findsOneWidget);               // "1 x price"
      expect(find.text('2 × ₹ 30.00'), findsOneWidget);
      expect(find.text('₹ 180.00'), findsOneWidget);                        // line price on the right
      expect(find.text('₹ 60.00'), findsOneWidget);                         // 2 x 30
      expect(find.text('×2'), findsOneWidget);                              // the badge on the photo
    });

    testWidgets('"+N more items" opens the rest, and "Show less" closes them', (tester) async {
      _orderService.items[100137] = fiveLines();
      await _pump(tester, _order('pending'), size: const Size(393, 1800));

      await tester.tap(find.text('more_items_count'));
      await tester.pumpAndSettle();
      expect(find.text('Paneer Tikka'), findsOneWidget);
      expect(find.text('Gulab Jamun'), findsOneWidget);
      expect(find.text('2 × ₹ 50.00'), findsOneWidget);
      expect(find.text('₹ 100.00'), findsNWidgets(2));                      // 2 x 50 on the line, and the order total (also 100)
      expect(find.text('show_less'), findsOneWidget);

      await tester.tap(find.text('show_less'));
      await tester.pumpAndSettle();
      expect(find.text('Paneer Tikka'), findsNothing);
      expect(find.text('more_items_count'), findsOneWidget);
    });

    testWidgets('exactly three items: all shown, no "more" row', (tester) async {
      _orderService.items[100137] = [_line('Chicken 65', 1, 140), _line('Butter Naan', 2, 30), _line('Paneer Tikka', 1, 160)];
      await _pump(tester, _order('pending'), size: const Size(393, 1200));
      expect(find.text('Chicken 65'), findsOneWidget);
      expect(find.text('Paneer Tikka'), findsOneWidget);
      expect(find.text('more_items_count'), findsNothing);
    });

    testWidgets('the total counts pieces, not lines (1 + 1 + 2 + 1 + 2 = 7 items)', (tester) async {
      _orderService.items[100137] = fiveLines();
      await _pump(tester, _order('pending'), size: const Size(393, 1200));
      expect(find.text('total  ·  7 items'), findsOneWidget);
    });

    testWidgets('variation and add-ons appear on one small line', (tester) async {
      _orderService.items[100137] = [
        _line('Chicken 65', 1, 140,
          foodVariation: [FoodVariation(name: 'Size', variationValues: [VariationValue(level: 'Large')])],
          addOns: [AddOn(name: 'Raita', quantity: 2)],
        ),
      ];
      await _pump(tester, _order('pending'));
      expect(find.text('Large  ·  Raita ×2'), findsOneWidget);
    });

    testWidgets('the items of an order are fetched once, however often the card is rebuilt', (tester) async {
      _orderService.items[100137] = fiveLines();
      await _pump(tester, _order('pending'));
      await _pump(tester, _order('pending'));
      expect(_orderService.detailsCalls.where((id) => id == 100137).length, 1);
    });

    testWidgets('items that cannot be loaded: no crash, the total falls back to the item count', (tester) async {
      _orderService.failDetails = true;
      await _pump(tester, _order('pending'));
      expect(tester.takeException(), isNull);
      expect(find.text('Chicken 65'), findsNothing);
      expect(find.text('total  ·  1 item'), findsOneWidget);
    });

    testWidgets('a prescription order has no item lines, so nothing is fetched', (tester) async {
      final OrderModel order = _order('pending')..prescriptionOrder = true;
      await _pump(tester, order);
      expect(_orderService.detailsCalls, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('items fit on every size and theme, even with long names and text x1.5', (tester) async {
      _orderService.items[100137] = [
        _line('Extra Large Hyderabadi Chicken Dum Biryani With Boiled Egg And Raita And Salan', 12, 1280.5,
          addOns: [AddOn(name: 'Extra Spicy Masala Gravy', quantity: 3), AddOn(name: 'Boneless', quantity: 1)]),
        _line('Butter Naan', 2, 30), _line('Paneer Tikka', 1, 160), _line('Gulab Jamun', 2, 50), _line('Cola', 3, 40),
      ];
      for(final Size size in const [Size(320, 900), Size(393, 900), Size(1280, 900)]) {
        for(final bool dark in [false, true]) {
          await tester.pumpWidget(const SizedBox());   // a fresh card each time: the previous one stayed expanded
          await _pump(tester, _order('pending', payment: 'cash_on_delivery')..deliveryCharge = 20..totalTaxAmount = 5, size: Size(size.width, 3000), dark: dark, textScale: 1.5);
          await tester.tap(find.text('more_items_count'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '${size.width} dark=$dark');
        }
      }
    });
  });

  group('buttons follow the order status', () {
    testWidgets('pending: Cancel + Accept order', (tester) async {
      await _pump(tester, _order('pending'));
      expect(find.text('cancel'), findsOneWidget);
      expect(find.text('accept_order'), findsOneWidget);
    });

    testWidgets('pending, cancel not allowed: only Accept order', (tester) async {
      Get.delete<SplashController>(force: true);
      Get.put<SplashController>(_FakeSplashController(cancelAllowed: false));
      await _pump(tester, _order('pending'));
      expect(find.text('cancel'), findsNothing);
      expect(find.text('accept_order'), findsOneWidget);
    });

    testWidgets('confirmed: Start cooking / processing', (tester) async {
      await _pump(tester, _order('confirmed'));
      expect(find.text('start_cooking'), findsOneWidget);
    });

    testWidgets('processing: Ready for handover', (tester) async {
      await _pump(tester, _order('processing'));
      expect(find.text('ready_for_handover'), findsOneWidget);
    });

    testWidgets('handover with self delivery: Mark as delivered', (tester) async {
      await _pump(tester, _order('handover'));
      expect(find.text('mark_as_delivered'), findsOneWidget);
    });

    testWidgets('handover without self delivery or take away: no button (delivery partner takes it)', (tester) async {
      Get.delete<ProfileController>(force: true);
      Get.put<ProfileController>(_FakeProfileController(selfDelivery: false));
      await _pump(tester, _order('handover'));
      expect(find.text('mark_as_delivered'), findsNothing);
    });

    testWidgets('picked up: note only, no button', (tester) async {
      await _pump(tester, _order('picked_up'));
      expect(find.text('item_is_on_the_way'), findsOneWidget);
      expect(find.text('accept_order'), findsNothing);
      expect(find.text('mark_as_delivered'), findsNothing);
    });

    for (final String status in ['delivered', 'canceled']) {
      testWidgets('$status: no buttons', (tester) async {
        await _pump(tester, _order(status));
        expect(find.text('accept_order'), findsNothing);
        expect(find.text('mark_as_delivered'), findsNothing);
        expect(find.text('ready_for_handover'), findsNothing);
      });
    }
  });

  group('Accept order: confirm and start cooking in one go (kitchens with a preparation time)', () {
    testWidgets('Accept asks for the preparation time first - nothing is sent yet', (tester) async {
      await _pump(tester, _order('pending'));
      await tester.tap(find.text('accept_order'));
      await tester.pumpAndSettle();
      expect(_dialogWasOpened(), isTrue);
      expect(find.text('accept_this_order'), findsOneWidget);
      expect(find.text('enter_preparation_time_in_minutes'), findsOneWidget);
      expect(_orderService.statusCalls, isEmpty);
    });

    testWidgets('the dialog offers 15, 30, 60 and 90 minutes as one-tap choices, and a tap fills the box', (tester) async {
      await _pump(tester, _order('pending'));
      await tester.tap(find.text('accept_order'));
      await tester.pumpAndSettle();
      for(final int minutes in [15, 30, 60, 90]) {
        expect(find.text('$minutes min_short'), findsOneWidget, reason: '$minutes');
      }
      expect(find.text('10 min_short'), findsNothing);
      await tester.tap(find.text('60 min_short'));
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '60');
    });

    testWidgets('submitting the time sends "confirmed" and then "processing" with that time', (tester) async {
      await _pump(tester, _order('pending'));
      await tester.tap(find.text('accept_order'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '25');
      await tester.tap(find.text('submit'));
      await tester.pumpAndSettle();
      expect(_orderService.statusCalls, [(status: 'confirmed', time: null), (status: 'processing', time: '25')]);
      await _letSnackbarGo(tester);
    });

    testWidgets('a kitchen without preparation time (not food) keeps Accept = confirm only, with the usual confirmation', (tester) async {
      final OrderModel order = _order('pending');
      order.moduleType = 'grocery';
      await _pump(tester, order);
      await tester.tap(find.text('accept_order'));
      expect(_dialogWasOpened(), isTrue);
      expect(find.text('enter_preparation_time_in_minutes'), findsNothing);
      expect(_orderService.statusCalls, isEmpty);
    });

    testWidgets('the controller: both steps work -> true, in the right order', (tester) async {
      await _pump(tester, _order('pending'));
      final bool done = await Get.find<OrderController>().acceptAndStartProcessing(100137, '20');
      expect(done, isTrue);
      expect(_orderService.statusCalls, [(status: 'confirmed', time: null), (status: 'processing', time: '20')]);
      await _letSnackbarGo(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('after Accept the seller stays on Pending while other orders are still pending', (tester) async {
      await _pump(tester, _order('pending'));
      _orderService.currentOrders = [_order('pending')];            // one more pending order is waiting
      await Get.find<OrderController>().getCurrentOrders();
      final OrderController controller = Get.find<OrderController>();
      expect(controller.runningOrders![controller.orderIndex].status, 'pending');
      expect(await controller.acceptAndStartProcessing(100137, '30'), isTrue);
      expect(controller.runningOrders![controller.orderIndex].status, 'pending');    // not moved to Cooking
      expect(controller.runningOrders![0].orderList, hasLength(1));
      await _letSnackbarGo(tester);
    });

    testWidgets('after Accept of the LAST pending order the seller is taken to the Cooking tab', (tester) async {
      await _pump(tester, _order('pending'));
      await Get.find<OrderController>().getCurrentOrders();       // builds the status tabs
      expect(Get.find<OrderController>().orderIndex, 0);           // Pending
      expect(await Get.find<OrderController>().acceptAndStartProcessing(100137, '30'), isTrue);
      final OrderController controller = Get.find<OrderController>();
      expect(controller.runningOrders![controller.orderIndex].status, 'cooking');
      await _letSnackbarGo(tester);
    });

    testWidgets('the controller: accepting fails -> cooking is NOT started', (tester) async {
      await _pump(tester, _order('pending'));
      _orderService.statusResults.add(false);
      final bool done = await Get.find<OrderController>().acceptAndStartProcessing(100137, '20');
      expect(done, isFalse);
      expect(_orderService.statusCalls, [(status: 'confirmed', time: null)]);
      await _letSnackbarGo(tester);
    });

    testWidgets('the controller: cooking is refused once -> it is tried again and works', (tester) async {
      await _pump(tester, _order('pending'));
      _orderService.statusResults.addAll([true, false, true]);
      final Future<bool> pending = Get.find<OrderController>().acceptAndStartProcessing(100137, '20');
      await tester.pump(const Duration(seconds: 2));      // the short wait before the second try
      expect(await pending, isTrue);
      expect(_orderService.statusCalls, [(status: 'confirmed', time: null), (status: 'processing', time: '20'), (status: 'processing', time: '20')]);
      await _letSnackbarGo(tester);
    });

    testWidgets('the controller: accepted but cooking is refused twice -> false, the order stays "confirmed" for a retry', (tester) async {
      await _pump(tester, _order('pending'));
      _orderService.statusResults.addAll([true, false, false]);
      final Future<bool> pending = Get.find<OrderController>().acceptAndStartProcessing(100137, '20');
      await tester.pump(const Duration(seconds: 2));
      expect(await pending, isFalse);
      expect(_orderService.statusCalls.map((call) => call.status), ['confirmed', 'processing', 'processing']);
      expect(Get.find<OrderController>().isLoading, isFalse);
      await _letSnackbarGo(tester);
    });
  });

  group('the cancellation dialog fits its content', () {
    /// Shows the dialog; returns the height of its content column (the Dialog frame itself always fills the screen).
    Future<double> dialogHeight(WidgetTester tester, {Size size = const Size(393, 852), bool dark = false}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(GetMaterialApp(
        theme: dark ? dark_() : light,
        home: const Scaffold(body: Center(child: CancellationDialogueWidget(orderId: 1, back: false))),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      return tester.getSize(find.descendant(of: find.byType(AppDialogShell), matching: find.byType(Column)).first).height;
    }

    testWidgets('one reason -> a short dialog, no big empty gap above the buttons', (tester) async {
      _orderService.cancelReasons = ['Problem'];
      final double height = await dialogHeight(tester);
      expect(find.text('Problem'), findsOneWidget);
      expect(height, lessThan(430));
    });

    testWidgets('four reasons -> taller, still well inside the screen', (tester) async {
      _orderService.cancelReasons = ['Out of stock', 'Kitchen is busy', 'Customer asked to cancel', 'Closing early'];
      final double height = await dialogHeight(tester);
      expect(height, greaterThan(400));
      expect(height, lessThan(700));
    });

    for(final int count in [15, 20, 30]) {
      testWidgets('$count reasons: the list scrolls inside the dialog, Submit stays on screen, the last reason can be chosen', (tester) async {
        _orderService.cancelReasons = List.generate(count, (i) => 'Reason ${i + 1} - an explanation long enough to wrap onto a second line on a phone');
        for(final ({Size size, bool dark}) setup in [(size: const Size(393, 852), dark: false), (size: const Size(320, 568), dark: true)]) {
          await tester.pumpWidget(const SizedBox());
          final double height = await dialogHeight(tester, size: setup.size, dark: setup.dark);
          expect(height, lessThanOrEqualTo(setup.size.height * 0.85), reason: '${setup.size}');
          // the buttons are always inside the screen
          expect(tester.getRect(find.text('submit')).bottom, lessThan(setup.size.height), reason: '${setup.size}');
          expect(tester.getRect(find.text('cancel')).bottom, lessThan(setup.size.height));
          // the last reason is off screen to begin with, but scrolls into view and can be chosen
          final Finder last = find.textContaining('Reason $count ');
          await tester.scrollUntilVisible(last, 120, scrollable: find.descendant(of: find.byType(AppDialogShell), matching: find.byType(Scrollable)).first);
          await tester.ensureVisible(last);
          await tester.pump();
          await tester.tap(last);
          await tester.pump();
          expect(Get.find<OrderController>().cancelReason, startsWith('Reason $count '));
          expect(tester.takeException(), isNull);
        }
      });
    }
  });

  group('tapping a button asks first', () {
    testWidgets('Confirm opens a confirmation dialog', (tester) async {
      await _pump(tester, _order('pending'));
      await tester.tap(find.text('accept_order'));
      expect(_dialogWasOpened(), isTrue);
    });

    testWidgets('Ready for handover opens a confirmation dialog', (tester) async {
      await _pump(tester, _order('processing'));
      await tester.tap(find.text('ready_for_handover'));
      expect(_dialogWasOpened(), isTrue);
    });
  });
}
