import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/widgets/order_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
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
class _FakeOrderService implements OrderServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileController extends ProfileController {
  _FakeProfileController({required this.selfDelivery}) : super(profileServiceInterface: _FakeProfileService());
  final bool selfDelivery;
  @override
  ProfileModel? get profileModel => ProfileModel(stores: Store(selfDeliverySystem: selfDelivery ? 1 : 0));
}

class _FakeSplashController extends SplashController {
  _FakeSplashController({this.cancelAllowed = true}) : super(splashServiceInterface: _FakeSplashService());
  final bool cancelAllowed;
  @override
  ConfigModel? get configModel => ConfigModel(
    currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2,
    orderConfirmationModel: 'restaurant', canceledByStore: cancelAllowed, orderDeliveryVerification: false,
  );
}

class _FakeOrderController extends OrderController {
  _FakeOrderController() : super(orderServiceInterface: _FakeOrderService());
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
}

ThemeData dark_() => dark;

/// The existing ConfirmationDialogWidget looks up six unrelated controllers (delivery, store,
/// campaign, banner, auth, booking). They are not set up here, so drawing it would fail for
/// reasons that have nothing to do with the card. The test only needs to know a dialog was
/// opened by the tap, which is known as soon as its route is pushed.
bool _dialogWasOpened() => Get.isDialogOpen ?? false;

void main() {
  setUp(() {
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

  group('buttons follow the order status', () {
    testWidgets('pending: Cancel + Confirm', (tester) async {
      await _pump(tester, _order('pending'));
      expect(find.text('cancel'), findsOneWidget);
      expect(find.text('confirm'), findsOneWidget);
    });

    testWidgets('pending, cancel not allowed: only Confirm', (tester) async {
      Get.delete<SplashController>(force: true);
      Get.put<SplashController>(_FakeSplashController(cancelAllowed: false));
      await _pump(tester, _order('pending'));
      expect(find.text('cancel'), findsNothing);
      expect(find.text('confirm'), findsOneWidget);
    });

    testWidgets('confirmed: Start cooking / processing', (tester) async {
      await _pump(tester, _order('confirmed'));
      expect(find.text('start_processing'), findsOneWidget);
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
      expect(find.text('confirm'), findsNothing);
      expect(find.text('mark_as_delivered'), findsNothing);
    });

    for (final String status in ['delivered', 'canceled']) {
      testWidgets('$status: no buttons', (tester) async {
        await _pump(tester, _order(status));
        expect(find.text('confirm'), findsNothing);
        expect(find.text('mark_as_delivered'), findsNothing);
        expect(find.text('ready_for_handover'), findsNothing);
      });
    }
  });

  group('tapping a button asks first', () {
    testWidgets('Confirm opens a confirmation dialog', (tester) async {
      await _pump(tester, _order('pending'));
      await tester.tap(find.text('confirm'));
      expect(_dialogWasOpened(), isTrue);
    });

    testWidgets('Ready for handover opens a confirmation dialog', (tester) async {
      await _pump(tester, _order('processing'));
      await tester.tap(find.text('ready_for_handover'));
      expect(_dialogWasOpened(), isTrue);
    });
  });
}
