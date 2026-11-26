import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/helper/eta_helper.dart';
import 'package:sixam_mart_store/features/order/widgets/order_action_buttons_widget.dart';
import 'package:sixam_mart_store/helper/date_converter_helper.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// Order card used by the running-orders list on Home and by the order history.
/// [showActions] adds the status-based action buttons (Confirm / Start cooking / ...);
/// only the running-orders list on Home turns them on.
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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color textColor = theme.textTheme.bodyLarge!.color!;
    final String formattedDate = DateConverterHelper.utcToDateTime(orderModel.createdAt!);
    final String formattedPrice = PriceConverterHelper.convertPrice(orderModel.orderAmount);
    final ({String? day, String window, bool overdue})? etaWindow = EtaHelper.windowLabel(orderModel);
    final bool isDelivery = orderModel.orderType == 'delivery';
    final bool isTakeAway = orderModel.orderType == 'take_away';
    final Color typeColor = isDelivery ? const Color(0xFF4F63D2) : isTakeAway ? const Color(0xFFE98B13) : theme.primaryColor;
    final int itemCount = orderModel.detailsCount ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        color: theme.cardColor,
        border: Border.all(color: theme.hintColor.withValues(alpha: 0.14)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        child: InkWell(
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
          onTap: () => Get.toNamed(RouteHelper.getOrderDetailsRoute(orderModel.id)),
          child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // --- TOP ROW: Order id + item count, status chip ---
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '${'order'.tr} ', style: robotoRegular.copyWith(color: textColor.withValues(alpha: 0.65))),
                        TextSpan(text: '#${orderModel.id}', style: robotoBold.copyWith(color: textColor)),
                        TextSpan(
                          text: '  ($itemCount ${itemCount < 2 ? 'item'.tr : 'items'.tr})',
                          style: robotoRegular.copyWith(color: textColor.withValues(alpha: 0.65), fontSize: Dimensions.fontSizeSmall),
                        ),
                        if (orderModel.edited ?? false)
                          TextSpan(
                            text: '  ${'edited'.tr}',
                            style: robotoMedium.copyWith(color: Colors.blueAccent, fontSize: Dimensions.fontSizeSmall),
                          ),
                      ]),
                      style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  _StatusBadge(status: orderModel.orderStatus),
                ]),
                const SizedBox(height: Dimensions.paddingSizeSmall),

                // --- CREATED DATE ---
                Row(children: [
                  Icon(Icons.calendar_today_outlined, size: 14, color: textColor.withValues(alpha: 0.6)),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                  Flexible(
                    child: Text(
                      formattedDate, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: textColor.withValues(alpha: 0.7)),
                    ),
                  ),
                ]),

                // --- ESTIMATED DELIVERY WINDOW (only where the platform promises one) ---
                if (etaWindow != null) ...[
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Row(children: [
                    Icon(Icons.access_time_rounded, size: 14, color: etaWindow.overdue ? Colors.orange : theme.primaryColor),
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                    Flexible(
                      child: Text(
                        etaWindow.day != null ? '${etaWindow.day}, ${etaWindow.window}' : etaWindow.window,
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: etaWindow.overdue ? Colors.orange : theme.primaryColor,
                        ),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                  ]),
                ],

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall + 2),
                  child: Divider(height: 1, thickness: 1, color: theme.hintColor.withValues(alpha: 0.18)),
                ),

                // --- BOTTOM ROW: order type (left) and payment + amount (right) ---
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Container(
                    height: 34, width: 34,
                    decoration: BoxDecoration(color: typeColor.withValues(alpha: 0.12), shape: BoxShape.circle),
                    child: Icon(
                      isDelivery ? Icons.delivery_dining_rounded : isTakeAway ? Icons.shopping_bag_outlined : Icons.restaurant_rounded,
                      size: 18, color: typeColor,
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('order_type'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: textColor.withValues(alpha: 0.65))),
                      const SizedBox(height: 2),
                      Text(
                        isDelivery ? 'home_delivery'.tr : (orderModel.orderType ?? '').tr,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: typeColor),
                      ),
                    ]),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  Flexible(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(
                        _getPaymentMethodText(orderModel.paymentMethod),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: textColor.withValues(alpha: 0.65)),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(formattedPrice, maxLines: 1, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: textColor)),
                      ),
                    ]),
                  ),
                ]),

                // --- ACTION BUTTONS (by status) ---
                if (showActions) OrderActionButtonsWidget(order: orderModel),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Pure helper method extracted outside the build tree logic
  String _getPaymentMethodText(String? paymentMethod) {
    if (paymentMethod == 'cash_on_delivery') return 'amount'.tr;
    if (paymentMethod == 'wallet') return 'wallet_payment'.tr;
    if (paymentMethod == 'cash') return 'cash'.tr;
    if (paymentMethod == 'digital_payment') return 'digital_payment'.tr;
    return paymentMethod?.replaceAll('_', ' ') ?? '';
  }
}

// Extracted const sub-widget to isolate status badge repaints
class _StatusBadge extends StatelessWidget {
  final String? status;
  const _StatusBadge({required this.status});

  static Color _colorFor(String? status, Color primary) {
    switch (status) {
      case 'pending':
        return const Color(0xFF3B82F6);
      case 'confirmed':
      case 'accepted':
        return const Color(0xFF0E9F8E);
      case 'processing':
        return const Color(0xFFE98B13);
      case 'handover':
        return const Color(0xFF7B61E8);
      case 'picked_up':
        return const Color(0xFF4F63D2);
      case 'delivered':
        return primary;
      default:
        return const Color(0xFFE5484D); // canceled, failed, refunded, ...
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color color = _colorFor(status, Theme.of(context).primaryColor);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 150),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall + 2, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        ),
        child: Text(
          status == 'picked_up' ? '${'item'.tr} ${'on_the_way'.tr}' : (status?.tr ?? ''),
          maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: color),
        ),
      ),
    );
  }
}
