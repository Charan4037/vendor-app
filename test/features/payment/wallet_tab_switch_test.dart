import 'dart:io';
import 'package:flutter/material.dart';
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
import 'package:sixam_mart_store/features/payment/screens/wallet_screen.dart';
import 'package:sixam_mart_store/features/payment/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' hide Module;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

class _S implements PaymentServiceInterface { @override dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i); }
class _P implements ProfileServiceInterface { @override dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i); }
class _SP implements SplashServiceInterface { @override dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i); }

class _Pay extends PaymentController {
  _Pay() : super(paymentServiceInterface: _S());
  int tab = 0;
  @override int get selectedIndex => tab;
  @override void setIndex(int i) { tab = i; update(); }
  @override List<WithdrawModel>? get withdrawList => List.generate(10, (i) => WithdrawModel(id: i, amount: 100.0 + i, status: 'Approved', bankName: 'Bank $i', requestedAt: '2026-09-18 08:04:00'));
  @override List<Transactions>? get transactions => [Transactions(id: 1, amount: 450, method: 'cash', paymentTime: '18 Sep 2026')];
  @override Future<void> getWithdrawList() async {}
  @override Future<List<WidthDrawMethodModel>?> getWithdrawMethodList() async => null;
  @override Future<void> getWalletPaymentList() async {}
}
class _Prof extends ProfileController {
  _Prof() : super(profileServiceInterface: _P());
  @override ProfileModel? get profileModel => ProfileModel(cashInHands: 0, balance: 1193, totalEarning: 1676, pendingWithdraw: 0, alreadyWithdrawn: 928, adjustable: false, overFlowWarning: false, overFlowBlockWarning: false, dynamicBalanceType: 'Payable balance', dynamicBalance: 1193, showPayNowButton: false);
  @override ModulePermissionModel? get modulePermission => ModulePermissionModel(wallet: true);
  @override Future<void> getProfile() async {}
}
class _Spl extends SplashController {
  _Spl() : super(splashServiceInterface: _SP());
  @override ConfigModel? get configModel => ConfigModel(currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2, disbursementType: 'manual');
}

void main() {
  testWidgets('switching tabs while scrolled never moves the tab bar or the scroll position', (tester) async {
    Get.reset();
    Get.put<PaymentController>(_Pay());
    Get.put<ProfileController>(_Prof());
    Get.put<SplashController>(_Spl());
    tester.view.physicalSize = const Size(393, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(GetMaterialApp(theme: light_theme.light, home: const WalletScreen()));
    for (int i = 0; i < 5; i++) { await tester.pump(const Duration(milliseconds: 100)); }

    final Finder seg = find.byType(WalletSegmented);
    final Finder scroll = find.byType(SingleChildScrollView).first;
    // scroll so the tab switch sits near the top, as a seller would while reading the list
    await tester.drag(scroll, const Offset(0, -420));
    await tester.pump(const Duration(milliseconds: 400));
    double y0 = tester.getTopLeft(seg).dy;
    double off0 = tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;

    await tester.tap(find.text('payment_history'));
    await tester.pump();
    double y1 = tester.getTopLeft(seg).dy;
    expect(y1, closeTo(y0, 0.5));                  // not even for one frame
    await tester.pump(const Duration(milliseconds: 400));
    double y2 = tester.getTopLeft(seg).dy;
    double off2 = tester.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
    expect(y2, closeTo(y0, 0.5));                  // the tab bar stays under the finger
    expect(off2, closeTo(off0, 0.5));              // and the page does not scroll by itself

    await tester.tap(find.text('withdraw_request'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getTopLeft(seg).dy, closeTo(y0, 0.5));   // nor when going back to the long list
    await tester.pumpWidget(const SizedBox());
  });
}
