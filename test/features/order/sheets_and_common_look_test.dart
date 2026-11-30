import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/models/config_model.dart' as config;
import 'package:sixam_mart_store/common/widgets/custom_loader_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_popup_menu_button.dart';
import 'package:sixam_mart_store/common/widgets/custom_time_picker_widget.dart';
import 'package:sixam_mart_store/common/widgets/custom_tool_tip_widget.dart';
import 'package:sixam_mart_store/common/widgets/label_widget.dart';
import 'package:sixam_mart_store/common/widgets/order_shimmer_widget.dart';
import 'package:sixam_mart_store/common/widgets/rating_bar_widget.dart';
import 'package:sixam_mart_store/common/widgets/switch_button_widget.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/out_of_stock_warning_bottom_sheet.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/edit_history_log_model.dart';
import 'package:sixam_mart_store/features/order/domain/services/order_service_interface.dart';
import 'package:sixam_mart_store/features/order/widgets/amount_input_dialogue_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/camera_button_sheet_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/collect_money_delivery_sheet_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/dialogue_image_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/edit_history_log_bottom_sheet_widget.dart';
import 'package:sixam_mart_store/features/order_edit/widgets/quantity_button_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/profile/domain/models/profile_model.dart' as profile;
import 'package:sixam_mart_store/features/profile/domain/services/profile_service_interface.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/features/splash/domain/services/splash_service_interface.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

const String _shots = 'C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/helper_reels';

class _ProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _OrderService implements OrderServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());
  @override
  profile.ProfileModel? get profileModel => profile.ProfileModel(outOfStockCount: 7, stores: profile.Store(module: profile.Module(moduleType: 'food')));
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());
  @override
  config.ConfigModel? get configModel => config.ConfigModel(currencySymbol: '₹', currencySymbolDirection: 'left', digitAfterDecimalPoint: 2);
}

class _Order extends OrderController {
  final List<EditLog>? logs;
  _Order({this.logs}) : super(orderServiceInterface: _OrderService());
  @override
  List<EditLog>? get editLogList => logs;
  @override
  Future<void> getEditHistoryLog(int orderId, int offset, {bool reload = false}) async {}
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

  Future<GlobalKey> open(WidgetTester tester, Widget screen, {bool dark = false, double width = 393, double height = 800, double scale = 1, List<EditLog>? logs}) async {
    Get.reset();
    Get.put<SplashController>(_Splash());
    Get.put<ProfileController>(_Profile());
    Get.put<OrderController>(_Order(logs: logs));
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
      File('$_shots/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 12));
  }

  Widget bottom(Widget sheet) => Scaffold(body: Align(alignment: Alignment.bottomCenter, child: sheet));

  final List<EditLog> logs = [
    EditLog(id: 1, remark: 'Quantity of Chicken Dum Biryani changed from 1 to 2', editedByLabel: 'Vendor (Sannip Kitchen)', createdAt: '2026-11-27T08:28:00.000000Z'),
    EditLog(id: 2, remark: 'Item added', editedByLabel: '', createdAt: '2026-11-27T08:40:00.000000Z'),
  ];

  final Map<String, Widget Function()> sheets = {
    'collect_money': () => bottom(const CollectMoneyDeliverySheetWidget(orderID: 1, verify: true, orderAmount: 12345.5, cod: true)),
    'collect_money_paid_online': () => bottom(const CollectMoneyDeliverySheetWidget(orderID: 1, verify: false, orderAmount: 100, cod: false)),
    'camera_sheet': () => bottom(const CameraButtonSheetWidget()),
    'take_picture': () => const Scaffold(body: DialogImageWidget()),
    'amount_input': () => const Scaffold(body: AmountInputDialogueWidget(orderId: 1, isItemPrice: true, amount: 250)),
    'edit_history': () => bottom(const EditHistoryLogBottomSheetWidget(orderId: 100154)),
    'out_of_stock': () => bottom(const OutOfStockWarningBottomSheet()),
  };

  for (final MapEntry<String, Widget Function()> entry in sheets.entries) {
    for (final bool dark in [false, true]) {
      for (final double width in [320, 393]) {
        testWidgets('${entry.key}: no overflow (${dark ? 'dark' : 'light'}, $width wide, text x1.4)', (tester) async {
          final GlobalKey key = await open(tester, entry.value(), dark: dark, width: width, scale: 1.4, height: 800, logs: entry.key == 'edit_history' ? logs : null);
          expect(tester.takeException(), isNull);
          await shot(tester, key, '${entry.key}_${dark ? 'dark' : 'light'}_${width.toInt()}');
          await close(tester);
        });
      }
    }
  }

  testWidgets('edit history: empty list shows the soft circle and the message', (tester) async {
    await open(tester, bottom(const EditHistoryLogBottomSheetWidget(orderId: 1)), logs: []);
    expect(find.text('no_data_found'), findsOneWidget);
    await close(tester);
  });

  for (final bool dark in [false, true]) {
    for (final double width in [320, 393]) {
      testWidgets('common widgets: no overflow (${dark ? 'dark' : 'light'}, $width wide, text x1.4)', (tester) async {
        final GlobalKey key = await open(
          tester,
          Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const OrderShimmerWidget(isEnabled: true),
            SwitchButtonWidget(icon: Icons.notifications_active_outlined, title: 'Order alerts', description: 'Ring the alarm when a new order comes in, even when the app is closed', isButtonActive: true, onTap: () {}),
            const SizedBox(height: 12),
            SwitchButtonWidget(icon: Icons.language, title: 'Language', languageName: 'English', onTap: () {}),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: CustomTimePickerWidget(title: 'Open time', time: '09:30:00', onTimeChanged: (_) {})),
              const SizedBox(width: 12),
              Expanded(child: CustomTimePickerWidget(title: 'Close time', time: null, onTimeChanged: (_) {})),
            ]),
            const SizedBox(height: 24),
            LabelWidget(labelText: 'Food type', padding: const EdgeInsets.all(12), child: const Text('Veg   Non veg')),
            const SizedBox(height: 16),
            Row(children: [
              const RatingBarWidget(rating: 3.5, ratingCount: 12),
              const SizedBox(width: 12),
              const CustomToolTip(message: 'A short hint'),
              const SizedBox(width: 12),
              CustomPopupMenuButton(
                items: const [MenuItem('Edit', Icons.edit, 1, Colors.blue), MenuItem('Delete', Icons.delete, 2, Colors.red)],
                onSelected: (_) {},
                child: const Icon(Icons.more_vert),
              ),
              const SizedBox(width: 12),
              QuantityButton(isIncrement: false, onTap: () {}),
              QuantityButton(isIncrement: true, onTap: () {}),
            ]),
            const SizedBox(height: 16),
            const SizedBox(height: 120, child: CustomLoaderWidget()),
          ]))),
          dark: dark, width: width, scale: 1.4, height: 1400,
        );
        expect(tester.takeException(), isNull);
        await shot(tester, key, 'common_${dark ? 'dark' : 'light'}_${width.toInt()}');
        await close(tester);
      });
    }
  }
}
