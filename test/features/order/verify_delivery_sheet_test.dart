import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:sixam_mart_store/api/api_client.dart' show MultipartBody;
import 'package:sixam_mart_store/common/models/config_model.dart' as cfg;
import 'package:sixam_mart_store/common/models/response_model.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/update_status_body_model.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/order/widgets/verify_delivery_sheet_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/theme/light_theme.dart';

class _FakeOrderService implements OrderServiceInterface {
  final List<({String? status, String? otp})> calls = [];
  bool accept = true;
  int historyReads = 0;

  @override
  List<MultipartBody> processMultipartData(List<XFile> pickedPrescriptions) => <MultipartBody>[];
  @override
  Future<OrderModel?> getOrderWithId(int orderId) async => OrderModel(id: orderId, orderStatus: 'delivered');
  @override
  Future<List<OrderModel>?> getCurrentOrders() async => <OrderModel>[];
  @override
  Future<PaginatedOrderModel?> getPaginatedOrderList(int offset, String status) async {
    historyReads++;
    return PaginatedOrderModel(totalSize: 0, orders: <OrderModel>[]);
  }
  @override
  Future<ResponseModel> updateOrderStatus(UpdateStatusBodyModel body, List<MultipartBody> proofAttachment) async {
    calls.add((status: body.status, otp: body.otp));
    return accept ? ResponseModel(true, 'Order delivered') : ResponseModel(false, 'OTP does not match');
  }
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _FakeOrderService _server = _FakeOrderService();

class _FakeOrderController extends OrderController {
  _FakeOrderController() : super(orderServiceInterface: _server);
}

class _FakeProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileController extends ProfileController {
  _FakeProfileController() : super(profileServiceInterface: _FakeProfileService());
  @override
  Future<void> getProfile() async {}
}

class _FakeSplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSplashController extends SplashController {
  _FakeSplashController() : super(splashServiceInterface: _FakeSplashService());
  @override
  cfg.ConfigModel? get configModel => cfg.ConfigModel(moduleConfig: cfg.ModuleConfig(module: cfg.Module(showRestaurantText: true)));
}

/// What the order details screen does with the answer of the OTP sheet.
bool? _sheetAnswer;
bool _sheetClosed = false;

Future<void> _open(WidgetTester tester, {required bool cod}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  _sheetAnswer = null;
  _sheetClosed = false;
  await tester.pumpWidget(GetMaterialApp(
    theme: light,
    unknownRoute: GetPage(name: '/home', page: () => const Scaffold(body: Text('HOME'))),
    home: Scaffold(body: Center(child: ElevatedButton(
      onPressed: () => Get.bottomSheet<bool>(
        VerifyDeliverySheetWidget(orderID: 100162, verify: true, orderAmount: 100, cod: cod), isScrollControlled: true,
      ).then((value) {
        _sheetAnswer = value;
        _sheetClosed = true;
      }),
      child: const Text('open'),
    ))),
  ));
  await tester.tap(find.text('open'));
  for(int i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _typeOtp(WidgetTester tester, String otp) async {
  await tester.enterText(find.byType(TextField), otp);
  await tester.pump();
}

Future<void> _tapVerify(WidgetTester tester) async {
  await tester.tap(find.text('verify'));
  for(int i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _letSnackbarGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  setUp(() {
    Get.reset();
    _server.calls.clear();
    _server.accept = true;
    _server.historyReads = 0;
    Get.put<SplashController>(_FakeSplashController());
    Get.put<ProfileController>(_FakeProfileController());
    Get.put<OrderController>(_FakeOrderController());
  });

  testWidgets('Verify stays off until all 4 digits are typed', (tester) async {
    await _open(tester, cod: true);
    await _typeOtp(tester, '12');
    await tester.tap(find.text('verify'), warnIfMissed: false);
    await tester.pump();
    expect(_server.calls, isEmpty);
  });

  testWidgets('cash on delivery: the right OTP delivers the order, the sheet closes and answers true (so the collect-money step can open)', (tester) async {
    await _open(tester, cod: true);
    await _typeOtp(tester, '4821');
    await _tapVerify(tester);
    expect(_server.calls.map((c) => (c.status, c.otp)), [('delivered', '4821')]);
    expect(find.text('otp_verification'), findsNothing);       // the sheet is gone
    expect(_sheetClosed, isTrue);
    expect(_sheetAnswer, isTrue);
    await _letSnackbarGo(tester);
  });

  testWidgets('paid online: the right OTP delivers the order and the seller is taken home', (tester) async {
    await _open(tester, cod: false);
    await _typeOtp(tester, '4821');
    await _tapVerify(tester);
    expect(_server.calls.map((c) => (c.status, c.otp)), [('delivered', '4821')]);
    expect(find.text('otp_verification'), findsNothing);
    await _letSnackbarGo(tester);
  });

  testWidgets('after the delivery the Orders tab history is read again, so it does not keep the old status', (tester) async {
    await _open(tester, cod: true);
    await _typeOtp(tester, '4821');
    await _tapVerify(tester);
    expect(_server.historyReads, 1);
    await _letSnackbarGo(tester);
  });

  testWidgets('a wrong OTP: nothing closes, the seller can type it again and the button comes back', (tester) async {
    _server.accept = false;
    await _open(tester, cod: true);
    await _typeOtp(tester, '0000');
    await _tapVerify(tester);
    expect(find.text('otp_verification'), findsOneWidget);     // still there
    expect(_sheetClosed, isFalse);
    expect(find.text('verify'), findsOneWidget);                // and can be pressed again
    await _letSnackbarGo(tester);
    _server.accept = true;
    await _typeOtp(tester, '4821');
    await _tapVerify(tester);
    expect(_server.calls.map((c) => c.otp), ['0000', '4821']);
    expect(_server.historyReads, 1);                          // read once, for the delivery that worked
    expect(_sheetClosed, isTrue);
    expect(_sheetAnswer, isTrue);
    await _letSnackbarGo(tester);
  });
}
