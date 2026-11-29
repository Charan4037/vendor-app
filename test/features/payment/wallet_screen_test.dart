import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart';
import 'package:sixam_mart_store/features/auth/domain/models/module_permission_model.dart';
import 'package:sixam_mart_store/features/payment/controllers/payment_controller.dart';
import 'package:sixam_mart_store/features/payment/domain/models/wallet_payment_model.dart';
import 'package:sixam_mart_store/features/payment/domain/models/withdraw_model.dart';
import 'package:sixam_mart_store/features/payment/domain/models/widthdrow_method_model.dart';
import 'package:sixam_mart_store/features/payment/domain/services/payment_service_interface.dart';
import 'package:sixam_mart_store/features/payment/screens/payment_history_screen.dart';
import 'package:sixam_mart_store/features/payment/screens/wallet_screen.dart';
import 'package:sixam_mart_store/features/payment/screens/withdraw_history_screen.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' hide Module;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

class _PaymentService implements PaymentServiceInterface {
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

class _Payment extends PaymentController {
  _Payment({this.empty = false}) : super(paymentServiceInterface: _PaymentService());
  final bool empty;
  int tab = 0;

  @override
  int get selectedIndex => tab;
  @override
  void setIndex(int index) {
    tab = index;
    update();
  }

  @override
  List<WithdrawModel>? get withdrawList => empty ? [] : [
        WithdrawModel(id: 1, amount: 169, status: 'Approved', bankName: 'Transferred Account', requestedAt: '2026-09-18 08:04:00'),
        WithdrawModel(id: 2, amount: 759, status: 'Approved', bankName: 'HDFC Bank', requestedAt: '2026-09-12 10:20:00'),
        WithdrawModel(id: 3, amount: 300, status: 'Pending', bankName: 'SBI', requestedAt: '2026-09-10 10:20:00'),
        WithdrawModel(id: 4, amount: 120, status: 'Denied', bankName: 'SBI', requestedAt: '2026-09-02 10:20:00'),
      ];

  @override
  List<Transactions>? get transactions => empty ? [] : [
        Transactions(id: 1, amount: 450, method: 'digital_payment', paymentTime: '18 Sep 2026, 11:02 AM'),
        Transactions(id: 2, amount: 120, method: 'cash', paymentTime: '10 Sep 2026, 02:30 PM'),
      ];

  @override
  Future<void> getWithdrawList() async {}
  @override
  Future<List<WidthDrawMethodModel>?> getWithdrawMethodList() async => null;
  @override
  Future<void> getWalletPaymentList() async {}
}

class _Profile extends ProfileController {
  _Profile({this.mode = 'withdraw'}) : super(profileServiceInterface: _ProfileService());
  /// 'withdraw' (balance beats cash in hand), 'pay' (cash in hand is more) or 'adjust'
  final String mode;

  @override
  ProfileModel? get profileModel => ProfileModel(
        cashInHands: mode == 'pay' ? 1193 : 0, balance: mode == 'pay' ? 0 : 1193, totalEarning: 1676, pendingWithdraw: 0, alreadyWithdrawn: 928,
        adjustable: mode != 'pay' ? false : true, overFlowWarning: mode == 'pay', overFlowBlockWarning: false,
        dynamicBalanceType: mode == 'pay' ? 'Payable balance' : 'Withdrawable balance', dynamicBalance: 1193, showPayNowButton: mode == 'pay',
      );
  @override
  ModulePermissionModel? get modulePermission => ModulePermissionModel(wallet: true);
  @override
  Future<void> getProfile() async {}
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  @override
  ConfigModel? get configModel => ConfigModel(
        currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2, disbursementType: 'manual', digitalPayment: true,
        activePaymentMethodList: [], minAmountToPayStore: 10,
      );
}

void main() {
  setUpAll(() async {
    final FontLoader roboto = FontLoader('Roboto');
    for (final String f in ['Regular', 'Medium', 'Bold']) {
      roboto.addFont(Future.value(ByteData.sublistView(File('assets/font/Roboto-$f.ttf').readAsBytesSync())));
    }
    await roboto.load();
    final FontLoader icons = FontLoader('MaterialIcons');
    icons.addFont(Future.value(ByteData.sublistView(File('C:/Users/Lenovo/fvm/versions/3.47.5/bin/cache/artifacts/material_fonts/materialicons-regular.otf').readAsBytesSync())));
    await icons.load();
  });

  Future<void> show(WidgetTester tester, Widget screen, {String mode = 'withdraw', bool dark = false, bool empty = false, double width = 393, double height = 1500, String? shot, int tab = 0, double scale = 1}) async {
    Get.reset();
    final _Payment payment = _Payment(empty: empty)..tab = tab;
    Get.put<PaymentController>(payment);
    Get.put<ProfileController>(_Profile(mode: mode));
    Get.put<SplashController>(_Splash());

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
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);

    if (shot != null) {
      await tester.runAsync(() async {
        final RenderRepaintBoundary b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final ui.Image img = await b.toImage(pixelRatio: 2);
        final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
        File('C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/wallet_$shot.png').writeAsBytesSync(data!.buffer.asUint8List());
      });
    }
    await tester.pumpWidget(const SizedBox());
  }

  testWidgets('wallet: withdraw', (tester) async {
    await show(tester, const WalletScreen(), shot: 'withdraw', height: 1100);
  });

  testWidgets('wallet: pay now with the warning, dark', (tester) async {
    await show(tester, const WalletScreen(), mode: 'pay', dark: true, shot: 'pay_dark', height: 1100);
  });

  testWidgets('wallet: payment history tab', (tester) async {
    await show(tester, const WalletScreen(), tab: 1, shot: 'tab2', height: 1100);
  });

  testWidgets('withdraw history page', (tester) async {
    await show(tester, const WithdrawHistoryScreen(), shot: 'withdraw_history', height: 700);
  });

  for (final double width in [320, 393, 800]) {
    for (final String mode in ['withdraw', 'pay']) {
      for (final bool dark in [false, true]) {
        testWidgets('wallet fits at $width ($mode, dark: $dark, big text)', (tester) async {
          await show(tester, const WalletScreen(), width: width, mode: mode, dark: dark, scale: 1.4, height: 1400);
        });
      }
    }
  }

  testWidgets('empty lists', (tester) async {
    await show(tester, const WalletScreen(), empty: true, shot: 'empty', height: 1000);
    await show(tester, const PaymentHistoryScreen(), empty: true);
    await show(tester, const WithdrawHistoryScreen(), empty: true);
  });
}
