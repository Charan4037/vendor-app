import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/order/controllers/order_controller.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/helper/price_converter_helper.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Collect money from customer": the last step of a cash-on-delivery order. A rounded sheet with the delivered picture in a soft
/// green circle, the amount to collect in a tinted panel and one green OK button.
class CollectMoneyDeliverySheetWidget extends StatelessWidget {
  final int? orderID;
  final bool? verify;
  final bool cod;
  final double? orderAmount;
  const CollectMoneyDeliverySheetWidget({super.key, required this.orderID, required this.verify, required this.orderAmount, required this.cod});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: GetBuilder<OrderController>(builder: (orderController) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [

              Container(
                height: 4, width: 40,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), color: t.divider),
              ),

              if(cod) ...[
                const SizedBox(height: 22),

                Container(
                  height: 96, width: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                  child: ClipOval(child: Image.asset(Images.deliveredSuccess, height: 72, width: 72, fit: BoxFit.cover)),
                ),
                const SizedBox(height: 16),

                Text(
                  'collect_money_from_customer'.tr, textAlign: TextAlign.center,
                  style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text),
                ),
                const SizedBox(height: 18),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.tileBorder)),
                  child: Column(children: [
                    Text(
                      '${'order_amount'.tr}:', textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: robotoMedium.copyWith(fontSize: 14, color: t.textMuted),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        PriceConverterHelper.convertPrice(orderAmount), textAlign: TextAlign.center, maxLines: 1, textDirection: TextDirection.ltr,
                        style: robotoBold.copyWith(fontSize: 30, height: 1.15, color: t.brandDark),
                      ),
                    ),
                  ]),
                ),
                SizedBox(height: verify! ? 20 : 24),
              ] else const SizedBox(height: 24),

              !orderController.isLoading ? CustomButtonWidget(
                buttonText: 'ok'.tr,
                radius: 14,
                onPressed: () {
                  if(verify!) {
                    Get.offAllNamed(RouteHelper.getInitialRoute());
                  } else {
                    Get.find<OrderController>().updateOrderStatus(orderID, 'delivered').then((success) {
                      if(success) {
                        Get.find<ProfileController>().getProfile();
                        Get.find<OrderController>().getCurrentOrders();
                        Get.offAllNamed(RouteHelper.getInitialRoute());
                      }
                    });
                  }
                },
              ) : SizedBox(
                height: 52,
                child: Center(child: SizedBox(height: 26, width: 26, child: CircularProgressIndicator(strokeWidth: 3, color: t.brand))),
              ),

            ]),
          );
        }),
      ),
    );
  }
}
