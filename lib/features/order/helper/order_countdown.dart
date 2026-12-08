import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/helper/eta_helper.dart';

/// The two clocks a seller works against:
///  1. a new order has to be accepted within [acceptWindow] of the moment the customer placed it;
///  2. once accepted the kitchen has the preparation time the seller typed in ("ready in ...").
/// This only does the sums - the ticking is done by `LiveCountdown`.
class OrderCountdown {
  OrderCountdown._();

  /// How long the seller has to accept a new order.
  static const Duration acceptWindow = Duration(minutes: 3);

  /// Below this much time left the accept countdown (its text and its bar) turns red.
  static const Duration urgentBelow = Duration(minutes: 1);

  /// The moment the accept time runs out (the order's placed time + [acceptWindow]). Null when the placed time is unknown.
  static DateTime? acceptDeadline(OrderModel? order) {
    final DateTime? placed = EtaHelper.parseServerTime(order?.createdAt);
    return placed?.add(acceptWindow);
  }

  /// The moment the food is due: when cooking started + the preparation time the seller typed in. Null when the order is not
  /// being cooked, or either of the two is unknown (or the numbers make no sense, e.g. a start more than a day away).
  static DateTime? readyAt(OrderModel? order, {DateTime? now}) {
    final int? prepMinutes = order?.processingTime;
    if(order == null || order.orderStatus != 'processing' || prepMinutes == null || prepMinutes <= 0) {
      return null;
    }
    final DateTime? started = EtaHelper.parseServerTime(order.processing);
    if(started == null) {
      return null;
    }
    final DateTime due = started.add(Duration(minutes: prepMinutes));
    if(due.difference(now ?? DateTime.now()).inHours.abs() > 24) {
      return null;
    }
    return due;
  }

  /// "09:42" / "1:05:00" - minutes and seconds (hours only when there are some). A moment that has passed shows 00:00.
  static String clock(Duration left) {
    final int total = left.isNegative ? 0 : left.inSeconds;
    final int hours = total ~/ 3600;
    final String minutes = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final String seconds = (total % 60).toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  /// How long ago a moment passed, same format as [clock] ("02:10" late).
  static String lateBy(Duration over) => clock(over.isNegative ? -over : over);
}
