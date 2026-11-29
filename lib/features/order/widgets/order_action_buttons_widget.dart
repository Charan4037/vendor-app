import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/order/helper/order_status_actions.dart';
import 'package:sixam_mart_store/features/order/widgets/order_card_tokens.dart';
import 'package:sixam_mart_store/features/order/widgets/cancellation_dialogue_widget.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/dimensions.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The action buttons of an order card, chosen by the order's status. The rules are the
/// same ones the order details screen applies to its swipe button, so a vendor can act on
/// an order straight from the list:
///
///  - pending (and this store confirms it) ........ Cancel (if allowed) + Confirm
///  - confirmed ................................... Start cooking / Start processing
///  - processing .................................. Ready for handover
///  - handover (self delivery / take away) ........ Mark as delivered
///  - on the way .................................. a short "on the way" note, no button
///
/// Every status change goes through [OrderController.updateOrderStatus], like the details screen. (Accept on a kitchen that gives a
/// preparation time goes through [OrderController.acceptAndStartProcessing]: confirm + start cooking in one tap.)
class OrderActionButtonsWidget extends StatelessWidget {
  final OrderModel order;
  const OrderActionButtonsWidget({super.key, required this.order});

  /// Whether this store may accept [order] right now (the new-order pop-up uses the same rule).
  static bool canConfirm(OrderModel order) {
    final bool selfDelivery = Get.find<ProfileController>().profileModel?.stores?.selfDeliverySystem == 1;
    final bool storeConfirms = Get.find<SplashController>().configModel?.orderConfirmationModel != 'deliveryman';
    return order.orderStatus == 'pending' && (order.orderType == 'take_away' || storeConfirms || selfDelivery);
  }

  @override
  Widget build(BuildContext context) {
    final SplashController splash = Get.find<SplashController>();
    final bool cancelAllowed = splash.configModel?.canceledByStore ?? false;
    final String? status = order.orderStatus;
    final bool takeAway = order.orderType == 'take_away';
    final bool selfDelivery = Get.find<ProfileController>().profileModel?.stores?.selfDeliverySystem == 1;

    final bool canConfirm = OrderActionButtonsWidget.canConfirm(order);
    final bool canStartCooking = status == 'confirmed' || (status == 'accepted' && order.confirmed != null);
    final bool canHandover = status == 'processing';
    final bool canDeliver = status == 'handover' && (takeAway || selfDelivery);
    final bool onTheWay = status == 'picked_up';

    if(!canConfirm && !canStartCooking && !canHandover && !canDeliver && !onTheWay) {
      return const SizedBox.shrink();
    }

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    /// The main button is a light tint of the card's colour with a matching border and dark text (design "final status colours");
    /// the "on the way" note likewise.
    final OrderStatusStyle style = OrderStatusStyle.of(status, dark: isDark);
    final Color accent = style.buttonText;
    final Color mainColor = style.buttonBackground;
    final Color mainBorder = style.buttonBorder;
    final Color onMain = style.buttonText;

    if(onTheWay) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall + 4),
          decoration: BoxDecoration(color: style.buttonBackground, borderRadius: BorderRadius.circular(14)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.delivery_dining_rounded, size: 20, color: accent),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Flexible(child: Text(
              'item_is_on_the_way'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 13, color: accent),
            )),
          ]),
        ),
      );
    }

    return GetBuilder<OrderController>(builder: (orderController) {
      final bool busy = orderController.isLoading;
      final bool restaurantText = splash.configModel?.moduleConfig?.module?.showRestaurantText ?? false;

      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Row(children: [

          if(canConfirm && cancelAllowed) ...[
            Expanded(flex: 10, child: _ActionButton(
              label: 'cancel'.tr, danger: true, busy: false, enabled: !busy,
              onTap: () {
                orderController.setOrderCancelReason('');
                /// back: false - this dialog is opened from the list, so the list must stay open.
                Get.dialog(CancellationDialogueWidget(orderId: order.id, back: false));
              },
            )),
            const SizedBox(width: 10),
          ],

          Expanded(flex: 17, child: _ActionButton(
            label: canConfirm ? 'accept_order'.tr
                : canStartCooking ? (restaurantText ? 'start_cooking'.tr : 'start_processing'.tr)
                : canHandover ? 'ready_for_handover'.tr
                : 'mark_as_delivered'.tr,
            busy: busy, enabled: !busy, color: mainColor, borderColor: mainBorder, onColor: onMain,
            /// a tick for "accept" / "delivered", an arrow for "move to the next step"
            leadingIcon: canConfirm || !(canStartCooking || canHandover) ? Icons.check_rounded : null,
            trailingIcon: canStartCooking || canHandover ? Icons.arrow_forward_rounded : null,
            onTap: () {
              if(canConfirm) {
                OrderStatusActions.confirm(order);
              } else if(canStartCooking) {
                OrderStatusActions.startProcessing(order);
              } else if(canHandover) {
                OrderStatusActions.handover(order);
              } else {
                _deliver(orderController, splash);
              }
            },
          )),

        ]),
      );
    });
  }

  void _deliver(OrderController orderController, SplashController splash) {
    final bool needsVerification = (splash.configModel?.orderDeliveryVerification ?? false) || order.paymentMethod == 'cash_on_delivery';
    if(needsVerification) {
      /// Delivery verification (OTP / cash collection / proof photo) lives on the details
      /// screen, so open it rather than skipping those steps.
      Get.toNamed(RouteHelper.getOrderDetailsRoute(order.id));
    } else {
      Get.dialog(ConfirmationDialogWidget(
        icon: Images.warning, title: 'are_you_sure_to_confirm'.tr, description: 'you_want_to_mark_this_order_as_delivered'.tr,
        onYesPressed: () {
          orderController.updateOrderStatus(order.id, AppConstants.delivered);
        },
      ), barrierDismissible: false);
    }
  }
}

/// Button of the order card design: 46 px high, radius 12. [danger] is Cancel (white, soft red outline, red text);
/// the other is the solid main action in [color] (the app green) with a soft shadow, an optional
/// tick before / arrow after the label.
class _ActionButton extends StatelessWidget {
  final String label;
  final bool danger;
  final bool busy;
  final bool enabled;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final Color? color;
  final Color? borderColor;
  final Color onColor;
  final VoidCallback onTap;
  const _ActionButton({required this.label, required this.onTap, this.color, this.borderColor, this.onColor = Colors.white, this.danger = false, this.busy = false, this.enabled = true, this.leadingIcon, this.trailingIcon});

  @override
  Widget build(BuildContext context) {
    final OrderCardColors c = OrderCardColors.of(context);
    final BorderRadius radius = BorderRadius.circular(12);
    final Color foreground = danger ? c.red : onColor;
    final Color main = color ?? c.green;
    final Color fill = enabled ? main : main.withValues(alpha: 0.5);

    /// The box (colour, outline, shadow) is a Container; the transparent Material + InkWell inside it show the tap ripple.
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      decoration: BoxDecoration(
        color: danger ? (c.dark ? c.card : const Color(0xFFFEF2F2)) : fill,
        borderRadius: radius,
        border: danger ? Border.all(color: c.cancelBorder, width: 1.5) : (borderColor != null ? Border.all(color: borderColor!, width: 1.5) : null),
        boxShadow: null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
            child: busy
                ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: foreground))
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if(leadingIcon != null) ...[Icon(leadingIcon, size: 18, color: foreground), const SizedBox(width: 8)],
                      Text(label, maxLines: 1, style: robotoBold.copyWith(fontSize: 15, color: foreground)),
                      if(trailingIcon != null) ...[const SizedBox(width: 8), Icon(trailingIcon, size: 18, color: foreground)],
                    ]),
                  ),
          ),
        ),
      ),
    );
  }
}
