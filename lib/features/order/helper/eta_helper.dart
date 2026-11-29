import 'package:get/get.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';

/// Reads the `eta` object the vendor order APIs attach to delivery orders and
/// turns it into something printable. A `null` return means "show nothing" —
/// the platform only promises a window where an admin configured one for the
/// order's (zone, module) pair.
class EtaHelper {
  EtaHelper._();

  /// Statuses where the order is finished, so the API stops estimating.
  static const List<String> closedStatuses = <String>[
    'delivered', 'canceled', 'failed', 'refunded', 'refund_requested', 'refund_request_canceled',
  ];

  static const List<String> _months = <String>[
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// `day` is null when the window falls on a day the label cannot resolve.
  /// `overdue` means the whole window has passed — style the row, do not hide it.
  static ({String? day, String window, bool overdue})? windowLabel(OrderModel? order) {
    if(order == null || order.orderType != 'delivery') {
      return null;
    }

    if(closedStatuses.contains(order.orderStatus)) {
      return null;
    }

    final bool overdue = order.eta?.overdue ?? false;

    /// When the window has passed the API sends wording ("Any minute now")
    /// instead of clock times, so fall back to that translated text.
    final String window = overdue
        ? (order.eta?.text?.trim() ?? '')
        : (order.eta?.window?.trim() ?? '');
    if(window.isEmpty) {
      return null;
    }

    return (day: overdue ? null : dayLabel(order.eta?.fromAt ?? order.scheduleAt), window: window, overdue: overdue);
  }

  /// The server's times come as UTC, sometimes with a zone ("2026-11-27T03:22:28+00:00") and sometimes without
  /// ("2026-11-27 02:58:28"). A time without a zone is UTC too, so it is read as UTC and then shown in the phone's own
  /// time zone - otherwise a seller in India sees every time 5 h 30 min early.
  static DateTime? parseServerTime(String? stamp) {
    if(stamp == null || stamp.trim().isEmpty) {
      return null;
    }
    final String text = stamp.trim();
    DateTime? parsed = DateTime.tryParse(text) ?? DateTime.tryParse(text.replaceFirst(' ', 'T'));
    if(parsed == null) {
      return null;
    }
    final bool hasZone = parsed.isUtc || RegExp(r'(Z|[+-]\d\d:?\d\d)$').hasMatch(text);
    if(!hasZone) {
      parsed = DateTime.utc(parsed.year, parsed.month, parsed.day, parsed.hour, parsed.minute, parsed.second);
    }
    return parsed.toLocal();
  }

  /// When the order is to be delivered, as a real moment in the phone's time zone:
  ///  - on time: the latest time promised (`to_at`) -> "Deliver by today, 8:57 AM"
  ///  - late: the server then moves `to_at` to "now" and puts the order's age into the minutes range ("24 - 1790 min"),
  ///    which says nothing to a seller, so the time the delivery was due (`from_at`) is used -> "Overdue - was due 27 Nov, 8:52 AM"
  /// Null when there is nothing trustworthy to show (not a delivery, finished, or the server sent no times).
  static ({DateTime at, bool overdue})? deliveryMoment(OrderModel? order, {DateTime? now}) {
    if(order == null || order.orderType != 'delivery' || closedStatuses.contains(order.orderStatus)) {
      return null;
    }
    final DateTime clock = now ?? DateTime.now();
    final DateTime? from = parseServerTime(order.eta?.fromAt);
    final DateTime? to = parseServerTime(order.eta?.toAt);
    final bool lateByServer = order.eta?.overdue ?? false;

    if(!lateByServer && to != null) {
      return (at: to, overdue: to.isBefore(clock));
    }
    if(lateByServer && from != null) {
      return (at: from, overdue: true);
    }
    return null;
  }

  static String? dayLabel(String? stamp) {
    if(stamp == null || stamp.length < 10) {
      return null;
    }

    try {
      final DateTime stampDay = DateTime.parse(stamp.substring(0, 10));
      final DateTime now = DateTime.now();
      final int dayGap = DateTime(stampDay.year, stampDay.month, stampDay.day)
          .difference(DateTime(now.year, now.month, now.day)).inDays;

      if(dayGap == 0) {
        return 'today'.tr;
      }
      if(dayGap == 1) {
        return 'tomorrow'.tr;
      }
      return '${stampDay.day.toString().padLeft(2, '0')} ${_months[stampDay.month - 1]}';
    } catch (_) {
      return null;
    }
  }
}
