import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/dashboard/widgets/required_permission_gate.dart';
import 'package:sixam_mart_store/theme/dark_theme.dart';
import 'package:sixam_mart_store/theme/light_theme.dart';

/// A phone whose permissions the test controls.
class _FakePhone implements RequiredPermissions {
  _FakePhone({this.notifications = false, this.background = false, this.needsBg = true});
  bool notifications;
  bool background;
  bool notificationsAreBlocked = false;   // the phone no longer shows its own question
  bool backgroundIsBlocked = false;
  /// what the seller does when the phone asks (true = taps "Allow")
  bool sellerAllowsWhenAsked = true;
  final bool needsBg;
  final List<String> calls = [];

  @override
  bool get needsBackground => needsBg;
  @override
  Future<bool> notificationsAllowed() async => notifications;
  @override
  Future<bool> backgroundAllowed() async => !needsBg || background;
  @override
  Future<bool> notificationsBlocked() async => notificationsAreBlocked;
  @override
  Future<bool> backgroundBlocked() async => backgroundIsBlocked;
  @override
  Future<void> requestNotifications() async {
    calls.add('request notifications');
    if(sellerAllowsWhenAsked) {
      notifications = true;
    }
  }
  @override
  Future<void> requestBackground() async {
    calls.add('request background');
    if(sellerAllowsWhenAsked) {
      background = true;
    }
  }
  @override
  Future<void> openSettings() async {
    calls.add('open settings');
  }
}

int _appTaps = 0;
final Finder _bigButton = find.byKey(const ValueKey('permission_allow_button'));
final Finder _notificationsRow = find.byKey(const ValueKey('permission_row_notifications'));
final Finder _backgroundRow = find.byKey(const ValueKey('permission_row_background'));

Future<void> _pump(WidgetTester tester, _FakePhone phone, {bool? enforced = true, bool dark = false, Size size = const Size(393, 852), double textScale = 1}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  _appTaps = 0;
  await tester.pumpWidget(GetMaterialApp(
    theme: dark ? darkTheme : light,
    builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
    home: Scaffold(body: RequiredPermissionGate(
      enforced: enforced, permissions: phone,
      child: Center(child: ElevatedButton(onPressed: () => _appTaps++, child: const Text('the app'))),
    )),
  ));
  await tester.pump();
  await tester.pump();
}

ThemeData get darkTheme => dark;

void main() {
  setUp(Get.reset);

  testWidgets('everything allowed: the app is open, no gate', (tester) async {
    await _pump(tester, _FakePhone(notifications: true, background: true));
    expect(find.text('permission_required_title'), findsNothing);
    await tester.tap(find.text('the app'));
    expect(_appTaps, 1);
  });

  testWidgets('notifications not allowed: the gate covers the app and the app cannot be used', (tester) async {
    await _pump(tester, _FakePhone(notifications: false, background: true));
    expect(find.text('permission_required_title'), findsOneWidget);
    expect(_bigButton, findsOneWidget);
    // the app is underneath, but untouchable (the tap lands on the gate)
    await tester.tap(find.text('the app'), warnIfMissed: false);
    expect(_appTaps, 0);
  });

  testWidgets('"run in background" not allowed (Android): the gate shows even when notifications are on', (tester) async {
    await _pump(tester, _FakePhone(notifications: true, background: false));
    expect(find.text('permission_required_title'), findsOneWidget);
    expect(find.text('permission_background_title'), findsOneWidget);
  });

  testWidgets('before the first look at the phone, the app never shows through (no flash)', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: false, background: false);
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    _appTaps = 0;
    await tester.pumpWidget(GetMaterialApp(
      theme: light,
      home: Scaffold(body: RequiredPermissionGate(enforced: true, permissions: phone, child: Center(child: ElevatedButton(onPressed: () => _appTaps++, child: const Text('the app'))))),
    ));
    // no extra pump: the permissions have not been read yet
    await tester.tap(find.text('the app'), warnIfMissed: false);
    expect(_appTaps, 0);
  });

  testWidgets('Allow asks the phone; once allowed the gate goes away by itself', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: false, background: true);
    await _pump(tester, phone);
    await tester.tap(_bigButton);
    await tester.pumpAndSettle();
    expect(phone.calls, ['request notifications']);
    expect(find.text('permission_required_title'), findsNothing);
    await tester.tap(find.text('the app'));
    expect(_appTaps, 1);
  });

  testWidgets('both missing: notifications first, then background, and only then the app opens', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: false, background: false);
    await _pump(tester, phone);
    await tester.tap(_bigButton);
    await tester.pumpAndSettle();
    expect(phone.calls, ['request notifications']);
    expect(find.text('permission_required_title'), findsOneWidget);          // still locked: background is missing
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);         // notifications ticked
    await tester.tap(_bigButton);
    await tester.pumpAndSettle();
    expect(phone.calls, ['request notifications', 'request background']);
    expect(find.text('permission_required_title'), findsNothing);
  });

  testWidgets('seller says no when the phone asks: still locked', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: false, background: true)..sellerAllowsWhenAsked = false;
    await _pump(tester, phone);
    await tester.tap(_bigButton);
    await tester.pumpAndSettle();
    expect(find.text('permission_required_title'), findsOneWidget);
    await tester.tap(find.text('the app'), warnIfMissed: false);
    expect(_appTaps, 0);
  });

  testWidgets('when the phone no longer asks, the big button opens the settings (and says so)', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: false, background: true)..notificationsAreBlocked = true;
    await _pump(tester, phone);
    expect(find.text('allow'), findsNothing);
    expect(find.text('permission_blocked_hint'), findsOneWidget);
    await tester.tap(find.text('permission_open_settings'));
    await tester.pumpAndSettle();
    expect(phone.calls, ['open settings']);
  });

  testWidgets('the seller can always open the settings by hand (some phones never show the question)', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: false, background: true);
    await _pump(tester, phone);
    await tester.tap(find.text('permission_open_settings'));
    expect(phone.calls, ['open settings']);
  });

  testWidgets('coming back from the settings with everything switched on opens the app; switching off later locks it again', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: false, background: true);
    await _pump(tester, phone);
    expect(find.text('permission_required_title'), findsOneWidget);

    phone.notifications = true;                                                // done in the phone's settings
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('permission_required_title'), findsNothing);

    phone.notifications = false;                                               // switched off again later
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('permission_required_title'), findsOneWidget);
  });


  testWidgets('each row can be tapped on its own: the background row asks for "run in background" even while notifications are also missing', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: false, background: false);
    await _pump(tester, phone);
    await tester.tap(_backgroundRow);
    await tester.pumpAndSettle();
    expect(phone.calls, ['request background']);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);              // background ticked
    expect(find.text('permission_required_title'), findsOneWidget);               // notifications still missing: still locked
    await tester.tap(_notificationsRow);
    await tester.pumpAndSettle();
    expect(phone.calls, ['request background', 'request notifications']);
    expect(find.text('permission_required_title'), findsNothing);
  });

  testWidgets('a row that is already allowed does nothing when tapped (no second question)', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: true, background: false);
    await _pump(tester, phone);
    await tester.tap(_notificationsRow);
    await tester.pump();
    expect(phone.calls, isEmpty);
  });

  testWidgets('a row the phone no longer asks about shows "settings" on its own button and opens the settings', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: true, background: false)..backgroundIsBlocked = true;
    await _pump(tester, phone);
    expect(find.descendant(of: _backgroundRow, matching: find.text('settings')), findsOneWidget);
    await tester.tap(_backgroundRow);
    await tester.pumpAndSettle();
    expect(phone.calls, ['open settings']);
  });

  testWidgets('the real flow: Allow on background, answered Yes, then the app opens - the tick shows before the page goes away', (tester) async {
    final _FakePhone phone = _FakePhone(notifications: true, background: false);
    await _pump(tester, phone);
    expect(find.descendant(of: _backgroundRow, matching: find.text('allow')), findsOneWidget);   // its own Allow button
    await tester.tap(_bigButton);
    await tester.pumpAndSettle();
    expect(phone.calls, ['request background']);
    expect(find.text('permission_required_title'), findsNothing);
    await tester.tap(find.text('the app'));
    expect(_appTaps, 1);
  });

  testWidgets('iPhone: only notifications are needed (no background step)', (tester) async {
    await _pump(tester, _FakePhone(notifications: false, background: false, needsBg: false));
    expect(find.text('permission_notifications_title'), findsOneWidget);
    expect(find.text('permission_background_title'), findsNothing);
  });

  testWidgets('not a phone (web / desktop): never gated', (tester) async {
    await _pump(tester, _FakePhone(notifications: false, background: false), enforced: false);
    expect(find.text('permission_required_title'), findsNothing);
    await tester.tap(find.text('the app'));
    expect(_appTaps, 1);
  });

  group('the gate fits every screen', () {
    for(final Size size in const [Size(320, 568), Size(393, 852), Size(768, 1024), Size(1280, 800)]) {
      for(final bool dark in [false, true]) {
        testWidgets('${size.width.toInt()}x${size.height.toInt()} dark=$dark, text x1.6', (tester) async {
          await _pump(tester, _FakePhone(notifications: false, background: false), dark: dark, size: size, textScale: 1.6);
          expect(find.text('permission_required_title'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
