import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/api/api_client.dart' show MultipartBody;
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/common/models/response_model.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/update_status_body_model.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/features/order/widgets/order_swipe_button_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' hide Module;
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

class _FakeProfileController extends ProfileController {
  _FakeProfileController() : super(profileServiceInterface: _FakeProfileService());
  @override
  ProfileModel? get profileModel => ProfileModel(stores: Store(selfDeliverySystem: 1));
  @override
  Future<void> getProfile() async {}
}

class _FakeSplashController extends SplashController {
  _FakeSplashController() : super(splashServiceInterface: _FakeSplashService());
  @override
  ConfigModel? get configModel => ConfigModel(
        currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2,
        moduleConfig: ModuleConfig(module: Module(showRestaurantText: true)),
      );
}

/// A tiny "server": it holds one order and changes its status when the app asks.
class _FakeServer implements OrderServiceInterface {
  final OrderModel stored = OrderModel(id: 7, orderStatus: 'confirmed', orderType: 'delivery', createdAt: '2026-11-20T10:00:00.000000Z');
  int detailsReads = 0;
  bool refuse = false;

  @override
  Future<OrderModel?> getOrderWithId(int orderId) async {
    detailsReads++;
    return OrderModel(id: stored.id, orderStatus: stored.orderStatus, orderType: stored.orderType, createdAt: stored.createdAt);
  }

  @override
  Future<ResponseModel> updateOrderStatus(UpdateStatusBodyModel body, List<MultipartBody> proof) async {
    if(refuse) {
      return ResponseModel(false, 'refused');
    }
    stored.orderStatus = body.status;
    return ResponseModel(true, 'updated');
  }

  @override
  List<MultipartBody> processMultipartData(List<dynamic> picked) => [];

  @override
  Future<List<OrderModel>?> getCurrentOrders() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(Widget child, {double width = 360}) => GetMaterialApp(
      theme: light,
      home: Scaffold(body: Center(child: SizedBox(width: width, child: child))),
    );

void main() {
  group('the order shows its new status as soon as the server accepts the change', () {
    late _FakeServer server;
    late OrderController controller;

    setUp(() {
      Get.reset();
      server = _FakeServer();
      controller = OrderController(orderServiceInterface: server);
      Get.put<OrderController>(controller);
      Get.put<ProfileController>(_FakeProfileController());
      Get.put<SplashController>(_FakeSplashController());
    });

    testWidgets('confirmed -> processing is visible on the open order at once (no manual refresh)', (tester) async {
      await tester.pumpWidget(_host(const SizedBox()));
      await controller.getOrderDetails(7);
      expect(controller.orderModel!.orderStatus, 'confirmed');

      final bool ok = await controller.updateOrderStatus(7, 'processing');
      expect(ok, isTrue);
      expect(controller.orderModel!.orderStatus, 'processing');   // updated without waiting for the 10 s timer
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('the order is read again after the change, so times and payment stay right too', (tester) async {
      await tester.pumpWidget(_host(const SizedBox()));
      await controller.getOrderDetails(7);
      final int before = server.detailsReads;
      await controller.updateOrderStatus(7, 'processing');
      await tester.pump(const Duration(milliseconds: 100));
      expect(server.detailsReads, greaterThan(before));
      expect(controller.orderModel!.orderStatus, 'processing');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a refused change leaves the status alone', (tester) async {
      await tester.pumpWidget(_host(const SizedBox()));
      await controller.getOrderDetails(7);
      server.refuse = true;
      final bool ok = await controller.updateOrderStatus(7, 'processing');
      expect(ok, isFalse);
      expect(controller.orderModel!.orderStatus, 'confirmed');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a change to a different order does not touch the open one', (tester) async {
      await tester.pumpWidget(_host(const SizedBox()));
      await controller.getOrderDetails(7);
      await controller.updateOrderStatus(99, 'processing');
      expect(controller.orderModel!.orderStatus, 'confirmed');
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('the swipe button', () {
    final OrderStatusStyle style = OrderStatusStyle.of('confirmed');

    Future<void> swipe(WidgetTester tester, double distance) async {
      final Finder handle = find.byIcon(Icons.keyboard_double_arrow_right_rounded).last;
      final TestGesture gesture = await tester.startGesture(tester.getCenter(handle));
      /// like a finger: many small moves
      for(int i = 0; i < 20; i++) {
        await gesture.moveBy(Offset(distance / 20, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump();
      /// let the glide home finish and the action start
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 16));
    }

    testWidgets('a full swipe runs the action once, with a spinner while it works', (tester) async {
      int calls = 0;
      final Completer<bool> work = Completer<bool>();
      await tester.pumpWidget(_host(OrderSwipeButton(label: 'Swipe to start cooking', style: style, onSwipe: () { calls++; return work.future; })));
      expect(find.text('Swipe to start cooking'), findsOneWidget);

      await swipe(tester, 400);
      await tester.pump(const Duration(milliseconds: 400));
      expect(calls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);   // working...

      work.complete(true);
      await tester.pump(const Duration(milliseconds: 400));
      expect(calls, 1);

      await tester.pumpWidget(const SizedBox());                        // the screen replaces the button
    });

    testWidgets('a short swipe springs back and does nothing', (tester) async {
      int calls = 0;
      await tester.pumpWidget(_host(OrderSwipeButton(label: 'Swipe', style: style, hint: false, onSwipe: () async { calls++; return true; })));
      final Offset start = tester.getCenter(find.byIcon(Icons.keyboard_double_arrow_right_rounded).last);

      await swipe(tester, 60);
      await tester.pump(const Duration(milliseconds: 600));
      expect(calls, 0);
      expect(tester.getCenter(find.byIcon(Icons.keyboard_double_arrow_right_rounded).last).dx, closeTo(start.dx, 1.5));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('when the action says no (seller backed out / server refused) the handle goes home', (tester) async {
      int calls = 0;
      await tester.pumpWidget(_host(OrderSwipeButton(label: 'Swipe', style: style, hint: false, onSwipe: () async { calls++; return false; })));
      final Offset start = tester.getCenter(find.byIcon(Icons.keyboard_double_arrow_right_rounded).last);

      await swipe(tester, 400);
      await tester.pump(const Duration(milliseconds: 900));
      expect(calls, 1);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.getCenter(find.byIcon(Icons.keyboard_double_arrow_right_rounded).last).dx, closeTo(start.dx, 1.5));

      /// and it can be swiped again
      await swipe(tester, 400);
      await tester.pump(const Duration(milliseconds: 900));
      expect(calls, 2);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('while idle the handle nudges to the right on its own, to show it can be swiped', (tester) async {
      await tester.pumpWidget(_host(OrderSwipeButton(label: 'Swipe', style: style, onSwipe: () async => true)));
      final Finder handle = find.byIcon(Icons.keyboard_double_arrow_right_rounded).last;
      final double start = tester.getCenter(handle).dx;

      double farthest = start;
      for (int i = 0; i < 60; i++) {                     // one loop is 2.2 s
        await tester.pump(const Duration(milliseconds: 40));
        farthest = farthest > tester.getCenter(handle).dx ? farthest : tester.getCenter(handle).dx;
      }
      expect(farthest, greaterThan(start + 25));          // it really travelled to the right
      await tester.pump(const Duration(milliseconds: 2200));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a disabled button does not nudge', (tester) async {
      await tester.pumpWidget(_host(OrderSwipeButton(label: 'Swipe', style: style, enabled: false, onSwipe: () async => true)));
      final Finder handle = find.byIcon(Icons.keyboard_double_arrow_right_rounded).last;
      final double start = tester.getCenter(handle).dx;
      for (int i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.getCenter(handle).dx, closeTo(start, 0.5));
      }
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a disabled button cannot be swiped', (tester) async {
      int calls = 0;
      await tester.pumpWidget(_host(OrderSwipeButton(label: 'Swipe', style: style, enabled: false, onSwipe: () async { calls++; return true; })));
      await swipe(tester, 400);
      await tester.pump(const Duration(milliseconds: 600));
      expect(calls, 0);
      await tester.pumpWidget(const SizedBox());
    });

    for (final double width in [300, 360, 600]) {
      for (final String status in ['pending', 'confirmed', 'processing', 'handover']) {
        testWidgets('fits at $width wide in the $status colours, long label too', (tester) async {
          await tester.pumpWidget(_host(OrderSwipeButton(
            label: 'Swipe if the order is ready for handover to the delivery person', style: OrderStatusStyle.of(status), onSwipe: () async => true,
          ), width: width));
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        });
      }
    }
  });
}
