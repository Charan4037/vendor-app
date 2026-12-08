import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:sixam_mart_store/api/api_client.dart' show MultipartBody;
import 'package:sixam_mart_store/common/models/config_model.dart' as cfg;
import 'package:sixam_mart_store/common/models/response_model.dart';
import 'package:sixam_mart_store/common/widgets/app_dialog_widgets.dart' show AppDialogShell;
import 'package:sixam_mart_store/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_store/features/auth/domain/services/auth_service_interface.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/new_request_dialog_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_cancellation_body_model.dart' as cancel_model;
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/update_status_body_model.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart' show OrderCardColors;
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' hide Module;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/features/store/domain/models/item_model.dart' show Item;
import 'package:sixam_mart_store/theme/dark_theme.dart';
import 'package:sixam_mart_store/theme/light_theme.dart';

class _FakeAuthService implements AuthServiceInterface {
  @override
  bool isNotificationActive() => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

String _moduleType = 'food';

class _FakeAuthController extends AuthController {
  _FakeAuthController() : super(authServiceInterface: _FakeAuthService());
  static bool loggedIn = true;
  @override
  String getModuleType() => _moduleType;
  @override
  bool isLoggedIn() => loggedIn;
}

class _FakeProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileController extends ProfileController {
  _FakeProfileController() : super(profileServiceInterface: _FakeProfileService());
  @override
  ProfileModel? get profileModel => ProfileModel(stores: Store(selfDeliverySystem: 1));
  @override
  Future<void> getProfile() async {}
}

class _FakeSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

bool _canCancel = true;

class _FakeSplashController extends SplashController {
  _FakeSplashController() : super(splashServiceInterface: _FakeSplashService());
  @override
  cfg.Module getModuleConfig(String? moduleType) => cfg.Module()..newVariation = moduleType == 'food';
  @override
  cfg.ConfigModel? get configModel => cfg.ConfigModel(
    currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 0, orderConfirmationModel: 'restaurant',
    canceledByStore: _canCancel, orderDeliveryVerification: false,
    moduleConfig: cfg.ModuleConfig(module: cfg.Module(showRestaurantText: true)),
  );
}

/// The server: hands out the order and its dishes, and records every status change.
class _FakeOrderService implements OrderServiceInterface {
  OrderModel? order;
  List<OrderModel> currentOrders = [];
  bool failNext = false;
  int itemsFailTimes = 0;
  List<OrderDetailsModel> items = [];
  final List<({String? status, String? time, String? reason})> statusCalls = [];

  @override
  List<MultipartBody> processMultipartData(List<XFile> pickedPrescriptions) => <MultipartBody>[];
  @override
  Future<OrderModel?> getOrderWithId(int orderId) async => order;
  @override
  Future<List<OrderDetailsModel>?> getOrderDetails(int orderID) async {
    if(itemsFailTimes > 0) {
      itemsFailTimes--;
      return null;
    }
    return items;
  }
  @override
  Future<List<OrderModel>?> getCurrentOrders() async => currentOrders;
  @override
  Future<cancel_model.OrderCancellationBodyModel?> getCancelReasons() async => cancel_model.OrderCancellationBodyModel(data: [
    cancel_model.Data(reason: 'Out of stock'), cancel_model.Data(reason: 'Kitchen is busy'),
  ]);
  @override
  Future<ResponseModel> updateOrderStatus(UpdateStatusBodyModel body, List<MultipartBody> proofAttachment) async {
    if(failNext) {
      failNext = false;
      return ResponseModel(false, 'could not update');
    }
    statusCalls.add((status: body.status, time: body.processingTime, reason: body.reason));
    return ResponseModel(true, 'status updated');
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _FakeOrderService _server = _FakeOrderService();

class _FakeOrderController extends OrderController {
  _FakeOrderController() : super(orderServiceInterface: _server);
}

OrderDetailsModel _dish(String name, int quantity, double price, {int veg = 1}) => OrderDetailsModel(
  itemDetails: Item(name: name, veg: veg), quantity: quantity, price: price, addOns: [], variation: [], foodVariation: [], totalAddOnPrice: 0,
);

OrderModel _newOrder({String module = 'food', String status = 'pending', DateTime? placed, String payment = 'digital_payment', bool cutlery = true, String? note = 'Less spicy please'}) => OrderModel(
  id: 100154, orderAmount: 390, createdAt: (placed ?? DateTime.now().toUtc()).toIso8601String(), detailsCount: 2, orderStatus: status,
  orderType: 'delivery', paymentMethod: payment, moduleType: module, cutlery: cutlery, orderNote: note,
  customer: Customer(fName: 'Priya', lName: 'Sharma'),
  deliveryAddress: DeliveryAddress(contactPersonName: 'Priya Sharma', address: '12, Park Street, Bailhongal'),
);

Future<void> _openPage(WidgetTester tester, {bool dark = false, Size size = const Size(393, 852), double textScale = 1, bool alarm = false, DateTime Function()? now}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(RepaintBoundary(key: _shotKey, child: GetMaterialApp(
    theme: dark ? dark_() : light,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
    home: Scaffold(body: Center(child: ElevatedButton(
      onPressed: () => Get.dialog(NewRequestDialogWidget(orderId: 100154, alarm: alarm, now: now)),
      child: const Text('open'),
    ))),
  )));
  await tester.tap(find.text('open'));
  /// no pumpAndSettle: the bell animation never stops
  for(int i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final GlobalKey _shotKey = GlobalKey();

ThemeData dark_() => dark;

Future<void> _closeEverything(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

Future<void> _letSnackbarGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(milliseconds: 600));
}

bool get _pageIsOpen => find.text('new_order_arrived').evaluate().isNotEmpty;

/// The Cancel button of the dialog that is open (the page has a Cancel button of its own).
Finder get _dialogCancel => find.descendant(of: find.byType(AppDialogShell), matching: find.text('cancel'));

/// Slides the green knob all the way over.
Future<void> _slideToAccept(WidgetTester tester) async {
  await tester.drag(find.byKey(const ValueKey('new_order_accept')), const Offset(600, 0));
  await tester.pump();
}

/// Types the minutes in the dialog that the slide opens, and presses Submit.
Future<void> _answerTimeDialog(WidgetTester tester, String minutes) async {
  await tester.enterText(find.byType(TextField), minutes);
  await tester.pump();
  await tester.tap(find.text('submit'));
  for(int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final List<int> _alarmStarts = [];
int _alarmStops = 0;

void main() {
  setUp(() {
    _alarmStarts.clear();
    _alarmStops = 0;
    NewRequestDialogWidget.alarmStarter = (int id) async {
      _alarmStarts.add(id);
      return true;
    };
    NewRequestDialogWidget.alarmStopper = () async {
      _alarmStops++;
    };
    _server.itemsFailTimes = 0;
    Get.reset();
    _moduleType = 'food';
    _canCancel = true;
    _server.statusCalls.clear();
    _server.failNext = false;
    _server.items = [_dish('Chicken Dum Biryani', 2, 180), _dish('Butter Naan', 1, 30)];
    _server.order = _newOrder();
    Get.put<AuthController>(_FakeAuthController());
    Get.put<ProfileController>(_FakeProfileController());
    Get.put<SplashController>(_FakeSplashController());
    Get.put<OrderController>(_FakeOrderController());
  });

  group('the 3 minutes to accept', () {
    LinearProgressIndicator bar(WidgetTester tester) => tester.widget<LinearProgressIndicator>(
      find.descendant(of: find.byKey(const ValueKey('accept_countdown')), matching: find.byType(LinearProgressIndicator)));

    testWidgets('a fresh order shows "Accept within ..." with a full bar, right above the swipe bar', (tester) async {
      _server.order = _newOrder(placed: DateTime.now().toUtc());
      await _openPage(tester);
      expect(find.byKey(const ValueKey('accept_countdown')), findsOneWidget);
      expect(find.text('accept_within'), findsOneWidget);
      expect(find.text('accept_time_over'), findsNothing);
      expect(bar(tester).value, greaterThan(0.95));
      expect(tester.getBottomLeft(find.byKey(const ValueKey('accept_countdown'))).dy, lessThan(tester.getTopLeft(find.byKey(const ValueKey('new_order_accept'))).dy));
      await _closeEverything(tester);
    });

    /// The colour of the countdown's text, and of its bar.
    Color textColor(WidgetTester tester) => tester.widget<Text>(find.text('accept_within')).style!.color!;
    Color barColor(WidgetTester tester) => (bar(tester).valueColor! as AlwaysStoppedAnimation<Color>).value;

    testWidgets('the bar empties as the time goes: half used after 1 min 30 s of the 3 minutes', (tester) async {
      final DateTime placed = DateTime.now().toUtc();
      _server.order = _newOrder(placed: placed);
      DateTime clock = placed;
      await _openPage(tester, now: () => clock);
      expect(bar(tester).value, closeTo(1.0, 0.01));
      clock = placed.add(const Duration(seconds: 90));
      await tester.pump(const Duration(seconds: 1));
      expect(bar(tester).value, closeTo(0.5, 0.01));
      expect(find.text('accept_within'), findsOneWidget);
      await _closeEverything(tester);
    });

    testWidgets('green while more than a minute is left; the text and the bar both turn red below 1 minute', (tester) async {
      final DateTime placed = DateTime.now().toUtc();
      _server.order = _newOrder(placed: placed);
      DateTime clock = placed;
      await _openPage(tester, now: () => clock);
      final Color green = OrderCardColors.of(tester.element(find.byKey(const ValueKey('accept_countdown')))).green;
      final Color red = OrderCardColors.of(tester.element(find.byKey(const ValueKey('accept_countdown')))).red;
      expect(textColor(tester), green);
      expect(barColor(tester), green);

      clock = placed.add(const Duration(seconds: 119));   // 1:01 left - still green
      await tester.pump(const Duration(seconds: 1));
      expect(textColor(tester), green);
      expect(barColor(tester), green);

      clock = placed.add(const Duration(seconds: 121));   // 0:59 left - red
      await tester.pump(const Duration(seconds: 1));
      expect(textColor(tester), red);
      expect(barColor(tester), red);
      await _closeEverything(tester);
    });

    testWidgets('when the 3 minutes are over it says so in red, and the order can still be accepted', (tester) async {
      _server.order = _newOrder(placed: DateTime.now().toUtc().subtract(const Duration(minutes: 5)));
      await _openPage(tester);
      expect(find.text('accept_time_over'), findsOneWidget);
      expect(find.text('accept_within'), findsNothing);
      expect(tester.widget<Text>(find.text('accept_time_over')).style!.color, OrderCardColors.of(tester.element(find.byKey(const ValueKey('accept_countdown')))).red);
      await _slideToAccept(tester);
      for(int i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(TextField), findsOneWidget);   // the preparation-time question still comes up
      await _closeEverything(tester);
    });
  });

  testWidgets('a full page: title, order id, every dish with quantity and price, bill with payment tag, cutlery, veg only, address, note', (tester) async {
    await _openPage(tester);
    expect(find.text('new_order_arrived'), findsOneWidget);
    expect(find.textContaining('#100154'), findsOneWidget);
    expect(find.text('2 × Chicken Dum Biryani'), findsOneWidget);
    expect(find.text('1 × Butter Naan'), findsOneWidget);
    expect(find.text('₹ 360'), findsOneWidget);            // 2 x 180
    expect(find.text('total_bill'), findsOneWidget);
    expect(find.text('PAID_ONLINE'), findsOneWidget);
    expect(find.text('₹ 390'), findsOneWidget);
    expect(find.text('send_cutlery'), findsOneWidget);
    expect(find.text('veg_only_order'), findsOneWidget);
    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('12, Park Street, Bailhongal'), findsOneWidget);
    expect(find.text('Less spicy please'), findsOneWidget);
    expect(find.text('set_food_preparation_time'), findsNothing);              // asked after the slide, not on the page
    expect(find.text('delivery_time'), findsOneWidget);
    expect(find.byKey(const ValueKey('delivery_time_text')), findsOneWidget);
    expect(find.text('swipe_to_accept'), findsOneWidget);
    expect(find.byKey(const ValueKey('new_order_accept')), findsOneWidget);
    expect(find.byKey(const ValueKey('new_order_reject')), findsOneWidget);
    expect(find.byKey(const ValueKey('new_order_close')), findsNothing);       // the seller has to answer: no cross
    expect(find.textContaining('('), findsNothing);                            // and no countdown
    expect(tester.takeException(), isNull);
    await _closeEverything(tester);
  });

  testWidgets('sliding to accept asks for the preparation time in a dialog; with a time it is accepted, goes to cooking, the page closes', (tester) async {
    await _openPage(tester);
    await _slideToAccept(tester);
    for(int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('enter_preparation_time_in_minutes'), findsOneWidget);   // the dialog
    expect(_server.statusCalls, isEmpty);                                      // nothing is sent before the time is given
    expect(find.text('15 min_short'), findsOneWidget);                         // quick choices
    expect(find.text('90 min_short'), findsOneWidget);
    await _answerTimeDialog(tester, '35');
    expect(_server.statusCalls.map((c) => c.status), ['confirmed', 'processing']);
    expect(_server.statusCalls.last.time, '35');
    expect(_pageIsOpen, isFalse);
    await _letSnackbarGo(tester);
    await _closeEverything(tester);
  });

  testWidgets('a quick choice in the dialog fills the time', (tester) async {
    await _openPage(tester);
    await _slideToAccept(tester);
    for(int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('60 min_short'));
    await tester.pump();
    await tester.tap(find.text('submit'));
    for(int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_server.statusCalls.last.time, '60');
    await _letSnackbarGo(tester);
    await _closeEverything(tester);
  });

  testWidgets('Cancel in the time dialog: nothing is accepted, the page stays and the knob comes back', (tester) async {
    await _openPage(tester);
    await _slideToAccept(tester);
    for(int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(_dialogCancel);
    for(int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_server.statusCalls, isEmpty);
    expect(_pageIsOpen, isTrue);
    expect(find.byKey(const ValueKey('new_order_accept')), findsOneWidget);
    await _slideToAccept(tester);                                              // it can be slid again
    for(int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('enter_preparation_time_in_minutes'), findsOneWidget);
    await tester.tap(_dialogCancel);
    await tester.pump(const Duration(seconds: 1));
    await _closeEverything(tester);
  });

  testWidgets('a kitchen without preparation time (not food): no time box, Accept only confirms', (tester) async {
    _server.order = _newOrder(module: 'grocery');
    await _openPage(tester);
    expect(find.text('set_food_preparation_time'), findsNothing);
    await _slideToAccept(tester);
    for(int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_server.statusCalls.map((c) => c.status), ['confirmed']);
    await _letSnackbarGo(tester);
    await _closeEverything(tester);
  });

  testWidgets('Reject asks for the reason, cancels the order, and closes the page', (tester) async {
    await _openPage(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('new_order_reject')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('new_order_reject')));
    for(int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('select_cancellation_reasons'), findsOneWidget);
    await tester.tap(find.text('Kitchen is busy'));
    await tester.pump();
    await tester.tap(find.text('submit'));
    for(int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_server.statusCalls.map((c) => c.status), ['canceled']);
    expect(_server.statusCalls.single.reason, 'Kitchen is busy');
    expect(_pageIsOpen, isFalse);
    await _letSnackbarGo(tester);
    await _closeEverything(tester);
  });

  testWidgets('backing out of the reason list keeps the page open and cancels nothing', (tester) async {
    await _openPage(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('new_order_reject')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('new_order_reject')));
    for(int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(_dialogCancel);
    for(int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_pageIsOpen, isTrue);
    expect(_server.statusCalls, isEmpty);
    await _closeEverything(tester);
  });

  testWidgets('when the store may not cancel orders there is no Reject button', (tester) async {
    _canCancel = false;
    await _openPage(tester);
    expect(find.byKey(const ValueKey('new_order_reject')), findsNothing);
    expect(find.byKey(const ValueKey('new_order_accept')), findsOneWidget);
    await _closeEverything(tester);
  });

  testWidgets('while the order waits there is no way to dodge it: no cross, and the back button does nothing', (tester) async {
    await _openPage(tester);
    expect(find.byKey(const ValueKey('new_order_close')), findsNothing);
    await tester.binding.handlePopRoute();
    for(int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_pageIsOpen, isTrue);
    expect(_server.statusCalls, isEmpty);
    await _closeEverything(tester);
  });

  testWidgets('a slide that stops half way does not accept; the knob goes back', (tester) async {
    await _openPage(tester);
    await tester.drag(find.byKey(const ValueKey('new_order_accept')), const Offset(120, 0));
    for(int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_server.statusCalls, isEmpty);
    expect(_pageIsOpen, isTrue);
    await _closeEverything(tester);
  });

  testWidgets('if the order cannot be accepted the page stays so it can be tried again', (tester) async {
    _server.failNext = true;
    await _openPage(tester);
    await _slideToAccept(tester);
    for(int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _answerTimeDialog(tester, '25');
    expect(_pageIsOpen, isTrue);
    await _letSnackbarGo(tester);
    await _slideToAccept(tester);
    for(int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _answerTimeDialog(tester, '25');
    expect(_server.statusCalls.map((c) => c.status), contains('confirmed'));
    expect(_pageIsOpen, isFalse);
    await _letSnackbarGo(tester);
    await _closeEverything(tester);
  });

  testWidgets('when the customer cancels while the page is open it stops ringing and offers "View order"', (tester) async {
    await _openPage(tester);
    expect(find.byKey(const ValueKey('new_order_accept')), findsOneWidget);
    _server.order = _newOrder(status: 'canceled');
    await tester.pump(NewRequestDialogWidget.checkEvery + const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('new_order_accept')), findsNothing);
    expect(find.byKey(const ValueKey('new_order_view')), findsOneWidget);
    expect(find.byKey(const ValueKey('new_order_close')), findsOneWidget);
    await _closeEverything(tester);
  });

  testWidgets('a scheduled order shows when it is scheduled for', (tester) async {
    _server.order = _newOrder()..scheduled = 1..scheduleAt = DateTime.now().toUtc().add(const Duration(hours: 3)).toIso8601String();
    await _openPage(tester);
    expect(find.textContaining('scheduled_for'), findsOneWidget);
    await _closeEverything(tester);
  });

  testWidgets('the special instructions are picked out and sit right under the items card, before the delivery card', (tester) async {
    await _openPage(tester);
    expect(find.byKey(const ValueKey('special_instructions_card')), findsOneWidget);
    expect(find.text('special_instructions'), findsOneWidget);
    expect(find.text('Less spicy please'), findsOneWidget);
    final double items = tester.getTopLeft(find.text('total_bill')).dy;
    final double note = tester.getTopLeft(find.byKey(const ValueKey('special_instructions_card'))).dy;
    final double delivery = tester.getTopLeft(find.text('home_delivery')).dy;
    expect(note, greaterThan(items));
    expect(note, lessThan(delivery));
    await _closeEverything(tester);
  });

  testWidgets('no instructions, no card', (tester) async {
    _server.order = _newOrder(note: null);
    await _openPage(tester);
    expect(find.byKey(const ValueKey('special_instructions_card')), findsNothing);
    await _closeEverything(tester);
  });

  testWidgets('a take-away order has no delivery time row', (tester) async {
    _server.order = _newOrder()..orderType = 'take_away';
    await _openPage(tester);
    expect(find.byKey(const ValueKey('delivery_time_text')), findsNothing);
    await _closeEverything(tester);
  });

  testWidgets('an order that is no longer pending offers only "View order"', (tester) async {
    _server.order = _newOrder(status: 'processing');
    await _openPage(tester);
    expect(find.byKey(const ValueKey('new_order_accept')), findsNothing);
    expect(find.byKey(const ValueKey('new_order_reject')), findsNothing);
    expect(find.byKey(const ValueKey('new_order_view')), findsOneWidget);
    await _closeEverything(tester);
  });

  testWidgets('the order cannot be read (no network): the page still offers "View order"', (tester) async {
    _server.order = null;
    await _openPage(tester);
    expect(find.byKey(const ValueKey('new_order_view')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _closeEverything(tester);
  });

  testWidgets('there is no countdown, however old the order is', (tester) async {
    _server.order = _newOrder(placed: DateTime.now().toUtc().subtract(const Duration(minutes: 30)));
    await _openPage(tester);
    expect(find.byKey(const ValueKey('new_order_accept')), findsOneWidget);
    expect(find.text('swipe_to_accept'), findsOneWidget);
    expect(find.textContaining('('), findsNothing);
    await _closeEverything(tester);
  });

  testWidgets('trips (rental) keep the short pop-up with View order', (tester) async {
    _moduleType = 'rental';
    await _openPage(tester);
    expect(find.text('view_order'), findsOneWidget);
    expect(find.byKey(const ValueKey('new_order_accept')), findsNothing);
    await _closeEverything(tester);
  });

  group('the alarm lives in the background service, so it survives closing the app', () {
    testWidgets('the page starts the alarm service when it opens and does not stop it while the order waits', (tester) async {
      await _openPage(tester, alarm: true);
      expect(_alarmStarts, [100154]);
      expect(_alarmStops, 0);
      await _closeEverything(tester);
      expect(_alarmStops, 0);                      // leaving the page by closing the app does not stop it
    });

    testWidgets('accepting stops it (the page closes)', (tester) async {
      await _openPage(tester, alarm: true);
      await _slideToAccept(tester);
      for(int i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await _answerTimeDialog(tester, '30');
      expect(_pageIsOpen, isFalse);
      expect(_alarmStops, greaterThan(0));
      await _letSnackbarGo(tester);
      await _closeEverything(tester);
    });

    testWidgets('if the seller taps the alarm notification (which stops it) the page starts it again while the order still waits', (tester) async {
      await _openPage(tester, alarm: true);
      expect(_alarmStarts.length, 1);
      await tester.pump(NewRequestDialogWidget.checkEvery + const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(_alarmStarts.length, greaterThan(1));
      await _closeEverything(tester);
    });

    testWidgets('when the customer cancels, the alarm is stopped and not started again', (tester) async {
      await _openPage(tester, alarm: true);
      _server.order = _newOrder(status: 'canceled');
      final int startsBefore = _alarmStarts.length;
      await tester.pump(NewRequestDialogWidget.checkEvery + const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(_alarmStops, greaterThan(0));
      expect(_alarmStarts.length, startsBefore);
      await _closeEverything(tester);
    });
  });

  group('the dishes', () {
    testWidgets('a first failed read is tried again by itself and the dishes then appear', (tester) async {
      _server.itemsFailTimes = 1;
      await _openPage(tester);
      expect(find.text('2 × Chicken Dum Biryani'), findsNothing);
      for(int i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('2 × Chicken Dum Biryani'), findsOneWidget);
      expect(find.byKey(const ValueKey('items_retry')), findsNothing);
      await _closeEverything(tester);
    });

    testWidgets('dishes that cannot be read at all: it says so with a Try again button, which works once the network is back', (tester) async {
      _server.itemsFailTimes = 99;
      await _openPage(tester);
      for(int i = 0; i < 14; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('could_not_load_items'), findsOneWidget);
      expect(find.byKey(const ValueKey('items_retry')), findsOneWidget);
      _server.itemsFailTimes = 0;
      await tester.tap(find.byKey(const ValueKey('items_retry')));
      for(int i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('2 × Chicken Dum Biryani'), findsOneWidget);
      expect(find.byKey(const ValueKey('items_retry')), findsNothing);
      await _closeEverything(tester);
    });
  });

  group('an order that came while the app was away (waiting order)', () {
    Future<void> pumpApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const GetMaterialApp(home: Scaffold(body: Text('home'))));
    }

    Future<void> openWaiting(WidgetTester tester) async {
      NewRequestDialogWidget.showWaitingOrder();
      for(int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    setUp(() {
      _server.currentOrders = [_newOrder()];
      _FakeAuthController.loggedIn = true;
    });

    testWidgets('a recent Pending order is put on the full page when the app is opened - once', (tester) async {
      await pumpApp(tester);
      await openWaiting(tester);
      expect(find.byKey(const ValueKey('new_order_accept')), findsOneWidget);
      Navigator.of(tester.element(find.byKey(const ValueKey('new_order_accept')))).pop();
      for(int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(_pageIsOpen, isFalse);
      await openWaiting(tester);                    // the seller already saw it: no second page
      expect(_pageIsOpen, isFalse);
      await _closeEverything(tester);
    });

    testWidgets('an old Pending order (a leftover) is not pushed in front of the seller', (tester) async {
      _server.currentOrders = [_newOrder(placed: DateTime.now().toUtc().subtract(const Duration(hours: 5)))..id = 100155];
      await pumpApp(tester);
      await openWaiting(tester);
      expect(_pageIsOpen, isFalse);
      await _closeEverything(tester);
    });

    testWidgets('nothing waiting: no page', (tester) async {
      _server.currentOrders = [];
      await pumpApp(tester);
      await openWaiting(tester);
      expect(_pageIsOpen, isFalse);
      await _closeEverything(tester);
    });

    testWidgets('a seller who is signed out gets no page', (tester) async {
      _FakeAuthController.loggedIn = false;
      await pumpApp(tester);
      await openWaiting(tester);
      expect(_pageIsOpen, isFalse);
      await _closeEverything(tester);
    });
  });

  group('the page fits every screen and theme', () {
    for(final Size size in const [Size(320, 568), Size(393, 852), Size(768, 1024)]) {
      for(final bool dark in [false, true]) {
        testWidgets('${size.width.toInt()}x${size.height.toInt()} dark=$dark, many dishes, text x1.5', (tester) async {
          _server.items = List.generate(9, (i) => _dish('Dish number ${i + 1} with a rather long name that wraps onto a second line', i + 1, 99.5, veg: i.isEven ? 1 : 0));
          await _openPage(tester, dark: dark, size: size, textScale: 1.5);
          expect(find.byKey(const ValueKey('new_order_accept')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await _closeEverything(tester);
        });
      }
    }
  });

  /// Pictures of the page for the seller to look at (written next to the other test pictures; nothing is asserted).
  Future<void> shotPage(WidgetTester tester, String name, {bool dark = false, int minutesAgo = 0, int secondsAgo = 20}) async {
    final FontLoader roboto = FontLoader('Roboto');
    for(final String weight in ['Regular', 'Medium', 'Bold']) {
      roboto.addFont(Future.value(ByteData.sublistView(File('assets/font/Roboto-$weight.ttf').readAsBytesSync())));
    }
    await roboto.load();
    final FontLoader icons = FontLoader('MaterialIcons');
    icons.addFont(Future.value(ByteData.sublistView(File('C:/Users/Lenovo/fvm/versions/3.47.5/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync())));
    await icons.load();

    final DateTime placed = DateTime.now().toUtc().subtract(Duration(minutes: minutesAgo, seconds: secondsAgo));
    _server.order = _newOrder(placed: placed);
    await _openPage(tester, dark: dark, size: const Size(393, 852), now: () => DateTime.now());
    for(int i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.runAsync(() async {
      final RenderRepaintBoundary boundary = _shotKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 2);
      final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/2ea57bf0-3e6d-4102-a6a4-48411794ab62/scratchpad/neworder_$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
    await _closeEverything(tester);
  }

  testWidgets('picture: blue page, countdown green', (tester) async => shotPage(tester, 'blue_green'));
  testWidgets('picture: blue page, countdown red (under 1 minute)', (tester) async => shotPage(tester, 'blue_red', minutesAgo: 2, secondsAgo: 20));
  testWidgets('picture: blue page, dark', (tester) async => shotPage(tester, 'blue_dark', dark: true));
}
