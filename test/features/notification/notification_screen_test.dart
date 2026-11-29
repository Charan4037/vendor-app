import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:sixam_mart_store/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_store/features/notification/domain/models/notification_model.dart';
import 'package:sixam_mart_store/features/notification/domain/services/notification_service_interface.dart';
import 'package:sixam_mart_store/features/notification/screens/notification_screen.dart';
import 'package:sixam_mart_store/features/notification/widgets/notification_widgets.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart' as dark_theme;
import 'package:sixam_mart_store/theme/light_theme.dart' as light_theme;

class _Service implements NotificationServiceInterface {
  _Service({this.items = const [], this.seen = 0});
  List<NotificationModel> items;
  int seen;
  int loads = 0;
  int? saved;

  @override
  Future<List<NotificationModel>?> getNotificationList() async {
    loads++;
    return List<NotificationModel>.of(items);
  }

  @override
  void saveSeenNotificationCount(int count) => saved = count;
  @override
  int? getSeenNotificationCount() => seen;
}

/// the server's own format: "2026-11-28 08:59:00" (UTC, no zone letter)
String _utc(DateTime local) => DateFormat('yyyy-MM-dd HH:mm:ss').format(local.toUtc());

NotificationModel _n(int id, DateTime at, {String title = 'Order notification', String body = 'New order alert, confirm to proceed'}) =>
    NotificationModel(id: id, title: title, description: body, createdAt: _utc(at));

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

  final DateTime now = DateTime.now();
  List<NotificationModel> sample() => [
        _n(1, now.subtract(const Duration(minutes: 5))),
        _n(2, now.subtract(const Duration(hours: 1)), title: 'Offer approved', body: 'Your BOGO offer is live for customers.'),
        _n(3, now.subtract(const Duration(hours: 3))),
        _n(4, now.subtract(const Duration(days: 1, hours: 2)), title: 'Payment received', body: 'We settled your weekly payout of 1,193 to your bank account. It can take one working day to show.'),
        _n(5, now.subtract(const Duration(days: 3))),
      ];

  late _Service service;

  Future<GlobalKey> open(WidgetTester tester, {_Service? svc, bool dark = false, double width = 393, double height = 800, double scale = 1}) async {
    Get.reset();
    service = svc ?? _Service(items: sample(), seen: 3);
    Get.put<NotificationController>(NotificationController(notificationServiceInterface: service));
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(
      key: key,
      child: MediaQuery(
        data: MediaQueryData(size: Size(width, height), textScaler: TextScaler.linear(scale)),
        child: GetMaterialApp(theme: dark ? dark_theme.dark : light_theme.light, home: const NotificationScreen()),
      ),
    ));
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return key;
  }

  Future<void> shot(WidgetTester tester, GlobalKey key, String name) async {
    await tester.runAsync(() async {
      final RenderRepaintBoundary b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image img = await b.toImage(pixelRatio: 2);
      final ByteData? data = await img.toByteData(format: ui.ImageByteFormat.png);
      File('C:/Users/Lenovo/AppData/Local/Temp/claude/430afe0c904578f3/830252de-51df-44ee-97d8-c2ccf2deb429/scratchpad/notif_$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  testWidgets('notifications are grouped under Today / Yesterday / a date, newest first', (tester) async {
    final GlobalKey key = await open(tester);
    expect(find.text('today'), findsOneWidget);
    expect(find.text('yesterday'), findsOneWidget);
    expect(find.byType(NotificationTile), findsWidgets);
    expect(find.text('Order notification'), findsWidgets);
    expect(find.text('Offer approved'), findsOneWidget);
    await shot(tester, key, 'list');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('only the notifications the seller has not seen yet are marked as new', (tester) async {
    await open(tester);                                  // 5 notifications, 3 seen before -> 2 new
    final List<NotificationTile> tiles = tester.widgetList<NotificationTile>(find.byType(NotificationTile)).toList();
    expect(tiles.length, 5);
    expect(tiles.where((t) => t.unread).length, 2);
    expect(tiles[0].unread && tiles[1].unread && !tiles[2].unread, isTrue);   // the two newest
    expect(service.saved, 5);                            // and now they count as seen
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tapping a notification opens it in full, and it can be closed', (tester) async {
    await open(tester);
    await tester.tap(find.text('Offer approved'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your BOGO offer is live for customers.'), findsNWidgets(2));   // the card and the open one
    await tester.tap(find.text('close'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Your BOGO offer is live for customers.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pull down refreshes even with only a few notifications', (tester) async {
    await open(tester, svc: _Service(items: [_n(1, now.subtract(const Duration(minutes: 5)))]));
    final int before = service.loads;
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    for (int i = 0; i < 12; i++) { await tester.pump(const Duration(milliseconds: 150)); }
    expect(service.loads, greaterThan(before));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('empty: a friendly message, and pulling down still refreshes', (tester) async {
    final GlobalKey key = await open(tester, svc: _Service());
    expect(find.text('no_notification_found'), findsOneWidget);
    await shot(tester, key, 'empty');
    final int before = service.loads;
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    for (int i = 0; i < 12; i++) { await tester.pump(const Duration(milliseconds: 150)); }
    expect(service.loads, greaterThan(before));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('day labels', (tester) async {
    await open(tester);
    final DateTime ref = DateTime(2026, 11, 28, 12);
    expect(notificationDayLabel(DateTime(2026, 11, 28), now: ref), 'today');
    expect(notificationDayLabel(DateTime(2026, 11, 27), now: ref), 'yesterday');
    expect(notificationDayLabel(DateTime(2026, 11, 20), now: ref), '20 Nov');
    expect(notificationDayLabel(DateTime(2025, 11, 20), now: ref), '20 Nov 2025');
    await tester.pumpWidget(const SizedBox());
  });

  for (final double width in [320, 393, 800]) {
    for (final bool dark in [false, true]) {
      testWidgets('fits at $width (dark: $dark, big text)', (tester) async {
        final GlobalKey key = await open(tester, width: width, dark: dark, scale: 1.4);
        expect(tester.takeException(), isNull);
        if (width == 393 && dark) await shot(tester, key, 'dark');
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
