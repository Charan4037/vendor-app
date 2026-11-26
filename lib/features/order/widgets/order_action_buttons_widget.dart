import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/input_dialog_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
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
/// Every status change goes through [OrderController.updateOrderStatus], like the details screen.
class OrderActionButtonsWidget extends StatelessWidget {
  final OrderModel order;
  const OrderActionButtonsWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final SplashController splash = Get.find<SplashController>();
    final bool selfDelivery = Get.find<ProfileController>().profileModel?.stores?.selfDeliverySystem == 1;
    final bool storeConfirms = splash.configModel?.orderConfirmationModel != 'deliveryman';
    final bool cancelAllowed = splash.configModel?.canceledByStore ?? false;
    final String? status = order.orderStatus;
    final bool takeAway = order.orderType == 'take_away';

    final bool canConfirm = status == 'pending' && (takeAway || storeConfirms || selfDelivery);
    final bool canStartCooking = status == 'confirmed' || (status == 'accepted' && order.confirmed != null);
    final bool canHandover = status == 'processing';
    final bool canDeliver = status == 'handover' && (takeAway || selfDelivery);
    final bool onTheWay = status == 'picked_up';

    if(!canConfirm && !canStartCooking && !canHandover && !canDeliver && !onTheWay) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);

    if(onTheWay) {
      return Padding(
        padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
        child: Row(children: [
          Icon(Icons.delivery_dining_rounded, size: 18, color: theme.primaryColor),
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
          Expanded(child: Text(
            'item_is_on_the_way'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: theme.primaryColor),
          )),
        ]),
      );
    }

    return GetBuilder<OrderController>(builder: (orderController) {
      final bool busy = orderController.isLoading;
      final bool restaurantText = splash.configModel?.moduleConfig?.module?.showRestaurantText ?? false;

      return Padding(
        padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
        child: Row(children: [

          if(canConfirm && cancelAllowed) ...[
            Expanded(flex: 4, child: _ActionButton(
              label: 'cancel'.tr, outlined: true, busy: false, enabled: !busy,
              onTap: () {
                orderController.setOrderCancelReason('');
                /// back: false - this dialog is opened from the list, so the list must stay open.
                Get.dialog(CancellationDialogueWidget(orderId: order.id, back: false));
              },
            )),
            const SizedBox(width: Dimensions.paddingSizeSmall),
          ],

          Expanded(flex: 6, child: _ActionButton(
            label: canConfirm ? 'confirm'.tr
                : canStartCooking ? (restaurantText ? 'start_cooking'.tr : 'start_processing'.tr)
                : canHandover ? 'ready_for_handover'.tr
                : 'mark_as_delivered'.tr,
            busy: busy, enabled: !busy,
            onTap: () {
              if(canConfirm) {
                _confirmOrder(orderController);
              } else if(canStartCooking) {
                _startProcessing(orderController, splash);
              } else if(canHandover) {
                _handover(orderController);
              } else {
                _deliver(orderController, splash);
              }
            },
          )),

        ]),
      );
    });
  }

  void _confirmOrder(OrderController orderController) {
    Get.dialog(ConfirmationDialogWidget(
      icon: Images.warning, title: 'are_you_sure_to_confirm'.tr, description: 'you_want_to_confirm_this_order'.tr,
      onYesPressed: () {
        orderController.updateOrderStatus(order.id, AppConstants.confirmed);
      },
    ), barrierDismissible: false);
  }

  void _startProcessing(OrderController orderController, SplashController splash) {
    if(splash.getModuleConfig(order.moduleType).newVariation ?? false) {
      /// Asks for the preparation time first, exactly like the details screen.
      Get.dialog(InputDialogWidget(
        icon: Images.warning,
        title: 'are_you_sure_to_confirm'.tr,
        description: 'enter_processing_time_in_minutes'.tr,
        onPressed: (String? time) {
          /// updateOrderStatus closes this dialog itself and refreshes the running orders.
          orderController.updateOrderStatus(order.id, AppConstants.processing, processingTime: time);
        },
      ));
    } else {
      Get.dialog(ConfirmationDialogWidget(
        icon: Images.warning, title: 'are_you_sure_to_confirm'.tr, description: 'you_want_to_start_processing_this_order'.tr,
        onYesPressed: () {
          orderController.updateOrderStatus(order.id, AppConstants.processing);
        },
      ), barrierDismissible: false);
    }
  }

  void _handover(OrderController orderController) {
    Get.dialog(ConfirmationDialogWidget(
      icon: Images.warning, title: 'are_you_sure_to_confirm'.tr, description: 'you_want_to_mark_this_order_ready_for_handover'.tr,
      onYesPressed: () {
        orderController.updateOrderStatus(order.id, AppConstants.handover);
      },
    ), barrierDismissible: false);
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

class _ActionButton extends StatelessWidget {
  final String label;
  final bool outlined;
  final bool busy;
  final bool enabled;
  final VoidCallback onTap;
  const _ActionButton({required this.label, required this.onTap, this.outlined = false, this.busy = false, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color fg = outlined ? theme.textTheme.bodyLarge!.color!.withValues(alpha: 0.8) : Colors.white;

    return Material(
      color: outlined ? Colors.transparent : (enabled ? theme.primaryColor : theme.primaryColor.withValues(alpha: 0.5)),
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          decoration: outlined ? BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(color: theme.hintColor.withValues(alpha: 0.5)),
          ) : null,
          child: busy
              ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault - 1, color: fg)),
                ),
        ),
      ),
    );
  }
}
