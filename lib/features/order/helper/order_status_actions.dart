import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_store/common/widgets/input_dialog_widget.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/order/domain/models/order_model.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/util/app_constants.dart';
import 'package:sixam_mart_store/util/images.dart';

/// The status steps a seller can take on an order, shared by the buttons on the order cards (Home) and the swipe
/// button on the order details screen, so both ask the same questions and make the same server calls.
///
/// Every method returns true once the step really went through, and false when the seller backed out of the question
/// or the server refused. (The controller refreshes the lists and the open details screen itself.)
class OrderStatusActions {
  OrderStatusActions._();

  static bool _asksPreparationTime(OrderModel order) => Get.find<SplashController>().getModuleConfig(order.moduleType).newVariation ?? false;

  /// Accept a new order. Kitchens that give a preparation time ask for it right away and then accept the order AND
  /// start cooking, so there is no separate "Confirmed" stop for the seller.
  static Future<bool> confirm(OrderModel order) async {
    final OrderController orderController = Get.find<OrderController>();
    if(_asksPreparationTime(order)) {
      final bool? done = await Get.dialog<bool>(InputDialogWidget(
        quickValues: const [15, 30, 60, 90],
        icon: Images.warning,
        title: 'accept_this_order'.tr,
        description: 'enter_preparation_time_in_minutes'.tr,
        onPressed: (String? time) {
          /// closes this dialog itself and refreshes the running orders
          orderController.acceptAndStartProcessing(order.id, time ?? '');
        },
      ), barrierDismissible: false);
      return done ?? false;
    }
    final bool? done = await Get.dialog<bool>(ConfirmationDialogWidget(
      icon: Images.warning, title: 'are_you_sure_to_confirm'.tr, description: 'you_want_to_confirm_this_order'.tr,
      onYesPressed: () {
        orderController.updateOrderStatus(order.id, AppConstants.confirmed);
      },
    ), barrierDismissible: false);
    return done ?? false;
  }

  /// Start cooking / processing a confirmed order. A kitchen that gives a preparation time always asks for it;
  /// otherwise [confirmFirst] decides between asking "are you sure?" (a tap on a card) and just doing it (a swipe is
  /// already a deliberate act).
  static Future<bool> startProcessing(OrderModel order, {bool confirmFirst = true}) async {
    final OrderController orderController = Get.find<OrderController>();
    if(_asksPreparationTime(order)) {
      final bool? done = await Get.dialog<bool>(InputDialogWidget(
        quickValues: const [15, 30, 60, 90],
        icon: Images.warning,
        title: 'are_you_sure_to_confirm'.tr,
        description: 'enter_processing_time_in_minutes'.tr,
        onPressed: (String? time) {
          /// updateOrderStatus closes this dialog itself and refreshes the running orders.
          orderController.updateOrderStatus(order.id, AppConstants.processing, processingTime: time);
        },
      ));
      return done ?? false;
    }
    if(!confirmFirst) {
      return orderController.updateOrderStatus(order.id, AppConstants.processing);
    }
    final bool? done = await Get.dialog<bool>(ConfirmationDialogWidget(
      icon: Images.warning, title: 'are_you_sure_to_confirm'.tr, description: 'you_want_to_start_processing_this_order'.tr,
      onYesPressed: () {
        orderController.updateOrderStatus(order.id, AppConstants.processing);
      },
    ), barrierDismissible: false);
    return done ?? false;
  }

  /// Mark the food / order ready for handover.
  static Future<bool> handover(OrderModel order, {bool confirmFirst = true}) async {
    final OrderController orderController = Get.find<OrderController>();
    if(!confirmFirst) {
      return orderController.updateOrderStatus(order.id, AppConstants.handover);
    }
    final bool? done = await Get.dialog<bool>(ConfirmationDialogWidget(
      icon: Images.warning, title: 'are_you_sure_to_confirm'.tr, description: 'you_want_to_mark_this_order_ready_for_handover'.tr,
      onYesPressed: () {
        orderController.updateOrderStatus(order.id, AppConstants.handover);
      },
    ), barrierDismissible: false);
    return done ?? false;
  }
}
