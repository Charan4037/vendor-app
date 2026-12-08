import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/helper/order_countdown.dart';
import 'package:sixam_mart_store/features/order/widgets/live_countdown_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_details_widgets.dart';

/// Words for the keys the countdown uses, so the tests can read the numbers.
class _Words extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    'en': {
      'ready_in_time': 'Ready in @time',
      'ready_late_by': 'Food is late by @time',
    },
  };
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(GetMaterialApp(
    translations: _Words(), locale: const Locale('en'), fallbackLocale: const Locale('en'),
    home: Scaffold(body: Center(child: child)),
  ));
}

OrderModel _order({String status = 'processing', String? processing, int? prep, String? createdAt}) =>
    OrderModel(id: 1, orderStatus: status, processing: processing, processingTime: prep, createdAt: createdAt);

void main() {
  group('the sums', () {
    test('the seller has 3 minutes from the moment the customer placed the order; red in the last minute', () {
      final DateTime placed = DateTime.utc(2026, 12, 3, 8, 0, 0);
      final DateTime? deadline = OrderCountdown.acceptDeadline(_order(status: 'pending', createdAt: '2026-12-03 08:00:00'));
      expect(deadline, placed.add(const Duration(minutes: 3)).toLocal());
      expect(OrderCountdown.acceptDeadline(_order(status: 'pending')), isNull);
      expect(OrderCountdown.acceptWindow, const Duration(minutes: 3));
      expect(OrderCountdown.urgentBelow, const Duration(minutes: 1));
    });

    test('the food is due when cooking started + the minutes the seller typed in', () {
      final DateTime now = DateTime.utc(2026, 12, 3, 8, 5).toLocal();
      final DateTime? due = OrderCountdown.readyAt(_order(processing: '2026-12-03 08:00:00', prep: 30), now: now);
      expect(due, DateTime.utc(2026, 12, 3, 8, 30).toLocal());
      expect(OrderCountdown.readyAt(_order(processing: '2026-12-03T08:00:00.000000Z', prep: 30), now: now), due);
    });

    test('no due moment when it is not cooking, or the start / minutes are missing', () {
      final DateTime now = DateTime.utc(2026, 12, 3, 8, 5).toLocal();
      expect(OrderCountdown.readyAt(_order(status: 'confirmed', processing: '2026-12-03 08:00:00', prep: 30), now: now), isNull);
      expect(OrderCountdown.readyAt(_order(processing: null, prep: 30), now: now), isNull);
      expect(OrderCountdown.readyAt(_order(processing: '2026-12-03 08:00:00', prep: null), now: now), isNull);
      expect(OrderCountdown.readyAt(_order(processing: '2026-12-03 08:00:00', prep: 0), now: now), isNull);
      expect(OrderCountdown.readyAt(null, now: now), isNull);
    });

    test('the clock reads mm:ss, with hours only when there are some, and never goes below zero', () {
      expect(OrderCountdown.clock(const Duration(minutes: 10)), '10:00');
      expect(OrderCountdown.clock(const Duration(minutes: 9, seconds: 5)), '09:05');
      expect(OrderCountdown.clock(const Duration(seconds: 59)), '00:59');
      expect(OrderCountdown.clock(const Duration(hours: 1, minutes: 5)), '1:05:00');
      expect(OrderCountdown.clock(const Duration(seconds: -30)), '00:00');
      expect(OrderCountdown.lateBy(const Duration(minutes: -2, seconds: -10)), '02:10');
    });
  });

  group('the live clock', () {
    testWidgets('ticks down every second and stops when the page is gone', (tester) async {
      DateTime clock = DateTime.utc(2026, 12, 3, 8, 0, 0);
      final DateTime deadline = clock.add(const Duration(minutes: 10));
      await _pump(tester, LiveCountdown(
        deadline: deadline, now: () => clock,
        builder: (context, left) => Text(OrderCountdown.clock(left)),
      ));
      expect(find.text('10:00'), findsOneWidget);

      clock = clock.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('09:59'), findsOneWidget);

      clock = clock.add(const Duration(minutes: 4, seconds: 59));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('05:00'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());   // nothing is left ticking (the test would fail on a pending timer)
    });

    testWidgets('the cooking line counts down "Ready in", then counts up "Food is late by"', (tester) async {
      DateTime clock = DateTime.utc(2026, 12, 3, 8, 0, 0);
      await _pump(tester, ReadyCountdownLine(deadline: clock.add(const Duration(minutes: 2)), now: () => clock));
      expect(find.text('Ready in 02:00'), findsOneWidget);
      expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);

      clock = clock.add(const Duration(seconds: 90));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Ready in 00:30'), findsOneWidget);

      clock = clock.add(const Duration(seconds: 30 + 70));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Food is late by 01:10'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the order details header shows the live cooking clock instead of the plain line', (tester) async {
      await _pump(tester, OrderStatusHeader(
        orderNumber: 'Order #1', status: 'processing', placedLine: 'placed now', timeLine: 'plain line should not show',
        readyAt: DateTime.now().add(const Duration(minutes: 25)),
      ));
      expect(find.byKey(const ValueKey('ready_countdown')), findsOneWidget);
      expect(find.textContaining('Ready in'), findsOneWidget);
      expect(find.text('plain line should not show'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('an overdue order: the whole header row (icon and words) is red', (tester) async {
      await _pump(tester, const OrderStatusHeader(
        orderNumber: 'Order #1', status: 'pending', placedLine: 'placed', timeLine: 'Overdue - was due 30 Nov, 12:16 AM', late: true,
      ));
      expect(find.byKey(const ValueKey('overdue_banner')), findsOneWidget);
      expect(tester.widget<Text>(find.text('Overdue - was due 30 Nov, 12:16 AM')).style!.color, overdueRed);
      expect(tester.widget<Icon>(find.descendant(of: find.byKey(const ValueKey('overdue_banner')), matching: find.byType(Icon))).color, overdueRed);
    });

    testWidgets('a late kitchen clock is red too', (tester) async {
      final DateTime clock = DateTime.utc(2026, 12, 3, 8, 0, 0);
      await _pump(tester, ReadyCountdownLine(deadline: clock.subtract(const Duration(minutes: 1)), now: () => clock, boxed: true));
      expect(tester.widget<Text>(find.text('Food is late by 01:00')).style!.color, overdueRed);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('without a cooking time the header keeps its normal line', (tester) async {
      await _pump(tester, const OrderStatusHeader(orderNumber: 'Order #1', status: 'confirmed', placedLine: 'placed now', timeLine: 'Deliver by today, 8:57 AM'));
      expect(find.byKey(const ValueKey('ready_countdown')), findsNothing);
      expect(find.text('Deliver by today, 8:57 AM'), findsOneWidget);
    });
  });
}
