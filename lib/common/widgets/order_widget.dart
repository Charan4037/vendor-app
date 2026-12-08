import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/helper/eta_helper.dart';
import 'package:sixam_mart_store/features/order/helper/order_countdown.dart';
import 'package:sixam_mart_store/features/order/widgets/live_countdown_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_action_buttons_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_items_widget.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Order card used by the running-orders list on Home and by the order history. It follows the design
/// "Order card A – refined":
///
///   +-----------------------------------------------------------+
///   | Order #100154                                  ( Pending )|   tinted header
///   | Placed today, 2:58 AM . Home delivery                     |
///   | (clock) Deliver by 3:27 AM                                |
///   +-----------------------------------------------------------+
///   | [photo x1]  Chicken Dum Biryani                     Rs 180|
///   |             1 x Rs 180                                    |
///   | ... first three items ...                                 |
///   | [ [img][img]  +2 more items                           v ] |
///   | +-------------------------------------------------------+ |
///   | | Total . 7 items                                Rs 505 | |
///   | | Cash on delivery                                      | |
///   | +-------------------------------------------------------+ |
///   | [ Cancel ]   [ v Accept order ]                           |
///   +-----------------------------------------------------------+
///
/// [showActions] adds the status-based buttons (Accept / Start cooking / ...); only Home's running list uses it.
class OrderWidget extends StatelessWidget {
  final OrderModel orderModel;
  final bool hasDivider;
  final bool isRunning;
  final bool showStatus;
  final bool showActions;

  const OrderWidget({
    super.key,
    required this.orderModel,
    required this.hasDivider,
    required this.isRunning,
    this.showStatus = false,
    this.showActions = false,
  });

  /// "Placed 27 Nov 2026, 8:28 AM": the real date and time, in the phone's own time zone (the server sends UTC).
  static String placedText(String createdAt) {
    final DateTime? created = EtaHelper.parseServerTime(createdAt);
    if(created == null) {
      return '${'placed'.tr} ${DateConverterHelper.utcToDateTime(createdAt)}';
    }
    return '${'placed'.tr} ${DateFormat('d MMM yyyy, h:mm a').format(created)}';
  }

  /// A moment for the delivery line: "today, 8:57 AM", "tomorrow, 8:57 AM", otherwise "28 Nov, 8:57 AM"
  /// (the year only when it is another year). A past moment always gets its date, never "today".
  static String momentText(DateTime at, {DateTime? now, bool pastMoment = false}) {
    final DateTime today = now ?? DateTime.now();
    final int dayGap = DateTime(at.year, at.month, at.day).difference(DateTime(today.year, today.month, today.day)).inDays;
    final String time = DateFormat('h:mm a').format(at);
    final String day = !pastMoment && dayGap == 0 ? 'today'.tr.toLowerCase()
        : !pastMoment && dayGap == 1 ? 'tomorrow'.tr.toLowerCase()
        : DateFormat(at.year == today.year ? 'd MMM' : 'd MMM yyyy').format(at);
    return '$day, $time';
  }

  /// Minutes left until the food is ready, for an order the kitchen is cooking: the moment cooking started plus
  /// the preparation time the vendor typed in. Null when either is unknown (or the numbers make no sense).
  static int? minutesToReady(OrderModel order, {DateTime? now}) {
    final DateTime clock = now ?? DateTime.now();
    final DateTime? due = OrderCountdown.readyAt(order, now: clock);
    return due == null ? null : (due.difference(clock).inSeconds / 60).ceil();
  }

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);
    final OrderStatusStyle status = OrderStatusStyle.of(orderModel.orderStatus, dark: c.dark);
    final String formattedPrice = PriceConverterHelper.convertPrice(orderModel.orderAmount);
    final bool isDelivery = orderModel.orderType == 'delivery';
    final String orderType = isDelivery ? 'home_delivery'.tr : (orderModel.orderType ?? '').tr;
    final bool edited = orderModel.edited ?? false;
    final BorderRadius radius = BorderRadius.circular(20);

    /// The clock line: "Ready in 18 min" while cooking, otherwise the real delivery moment - "Deliver by today, 8:57 AM",
    /// or, when late, "Overdue - was due 27 Nov, 8:52 AM". Never a bare minutes range.
    String? timeLine;
    bool lateLine = false;
    const Color timeColor = Colors.white;   // the clock line is bold white text on the gradient header
    /// While cooking the line is a live countdown ("Ready in 12:34", ticking every second) - drawn by ReadyCountdownLine below.
    final DateTime? readyAt = OrderCountdown.readyAt(orderModel);
    final ({DateTime at, bool overdue})? due = EtaHelper.deliveryMoment(orderModel);
    if(readyAt != null) {
      timeLine = null;
    } else if(due != null) {
      lateLine = due.overdue;
      timeLine = due.overdue
          ? 'overdue_was_due'.trParams({'time': momentText(due.at, pastMoment: true)})
          : '${'deliver_by'.tr} ${momentText(due.at)}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: c.card, borderRadius: radius, border: Border.all(color: c.border), boxShadow: c.shadow),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => Get.toNamed(RouteHelper.getOrderDetailsRoute(orderModel.id)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            /// Header: number, placed time and type, delivery / ready time - and the status on the right
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(gradient: status.gradient),   // gradient header, as in the design
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                /// number on the left, status on the right; the lines below then use the full width
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(child: Text('${'order'.tr} #${orderModel.id}', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: Colors.white))),
                  const SizedBox(width: 10),
                  _StatusPill(status: orderModel.orderStatus, style: status),
                ]),
                const SizedBox(height: 6),
                Text(
                  '${placedText(orderModel.createdAt!)}  ·  $orderType${edited ? '  ·  ${'edited'.tr}' : ''}',
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: status.subtle),
                ),
                if(readyAt != null) ...[
                  const SizedBox(height: 8),
                  ReadyCountdownLine(key: ValueKey('ready_${orderModel.id}'), deadline: readyAt, boxed: true),
                ] else if(timeLine != null && lateLine) ...[
                  /// overdue: the whole row in red (icon and words) so a late order is spotted at a glance in the list
                  const SizedBox(height: 8),
                  OverdueBanner(key: ValueKey('overdue_${orderModel.id}'), text: timeLine),
                ] else if(timeLine != null) ...[
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.schedule_rounded, size: 16, color: timeColor),
                    const SizedBox(width: 6),
                    Flexible(child: Text(timeLine, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 13, height: 1.25, color: timeColor))),
                  ]),
                ],
              ]),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                /// The items: first three, then "+N more items" (keeps its own space below)
                OrderCardItemsWidget(key: ValueKey('items_${orderModel.id}'), order: orderModel),

                /// Total, item count and how it is paid
                GetBuilder<OrderController>(key: ValueKey('total_${orderModel.id}'), id: 'order_items_${orderModel.id}', builder: (orderController) {
                  final List<OrderDetailsModel>? items = orderController.cachedOrderItems(orderModel);
                  final int pieces = items != null && items.isNotEmpty ? OrderCardItemsWidget.totalQuantity(items) : (orderModel.detailsCount ?? 0);
                  final String payment = _paymentText(orderModel.paymentMethod);

                  /// A soft grey panel: "Total · 7 items" and how it is paid on the left, the amount big on the right
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(color: c.text.withValues(alpha: c.dark ? 0.08 : 0.05), borderRadius: BorderRadius.circular(14)),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(
                            '${'total'.tr}  ·  $pieces ${pieces == 1 ? 'item'.tr : 'items'.tr}', maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: robotoBold.copyWith(fontSize: 14.5, color: c.text),
                          ),
                          if(payment.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(payment, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: c.muted)),
                          ],
                        ]),
                      ),
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 150),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(formattedPrice, maxLines: 1, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 24, height: 1.1, color: c.text)),
                        ),
                      ),
                    ]),
                  );
                }),

                /// Buttons (by status)
                if(showActions) OrderActionButtonsWidget(order: orderModel),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  /// In words a shop owner uses: "Cash On Delivery" means the rider collects this amount.
  String _paymentText(String? paymentMethod) {
    if(paymentMethod == 'cash_on_delivery') return 'cash_on_delivery'.tr;
    if(paymentMethod == 'wallet') return 'wallet_payment'.tr;
    if(paymentMethod == 'cash') return 'cash'.tr;
    if(paymentMethod == 'digital_payment') return 'digital_payment'.tr;
    return paymentMethod?.replaceAll('_', ' ') ?? '';
  }
}

/// Status as a soft pill with a dot (design: 12 px bold, dot 6 px).
class _StatusPill extends StatelessWidget {
  final String? status;
  final OrderStatusStyle style;
  const _StatusPill({required this.status, required this.style});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 150),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(height: 6, width: 6, decoration: BoxDecoration(color: style.badgeText, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              status == 'picked_up' ? '${'item'.tr} ${'on_the_way'.tr}' : (status?.tr ?? ''),
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 12, color: style.badgeText),
            ),
          ),
        ]),
      ),
    );
  }
}
