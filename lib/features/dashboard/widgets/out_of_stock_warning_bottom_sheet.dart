import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_store/helper/route_helper.dart';
import 'package:sixam_mart_store/util/images.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// "Warning - N products are low on stock": a rounded sheet with the alert picture in a soft warm circle, the count in bold and one
/// green "View details" button.
class OutOfStockWarningBottomSheet extends StatelessWidget {
  const OutOfStockWarningBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    int outOfStockCount = Get.find<ProfileController>().profileModel!.outOfStockCount!;

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Container(
              height: 4, width: 40,
              decoration: BoxDecoration(color: t.divider, borderRadius: BorderRadius.circular(999)),
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(mainAxisSize: MainAxisSize.min, children: [

                Container(
                  height: 88, width: 88, alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.badgeWarnBg, shape: BoxShape.circle),
                  child: Image.asset(Images.alert, width: 48),
                ),
                const SizedBox(height: 16),

                Text(
                  'warning'.tr,
                  textAlign: TextAlign.center,
                  style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text),
                ),
                const SizedBox(height: 10),

                Text.rich(
                  TextSpan(
                    text: outOfStockCount > 3 ? '${outOfStockCount > outOfStockCount - 1 ? '${outOfStockCount - 1}${'more'.tr}' : outOfStockCount}' : outOfStockCount.toString(),
                    style: robotoBold.copyWith(fontSize: 15.5, height: 1.4, color: t.text),
                    children: [
                      TextSpan(
                        text: outOfStockCount > 3 ? ' ${outOfStockCount > outOfStockCount - 1 ? 'products_are_low_on_stock'.tr : 'product_is_low_on_stock'.tr}' : 'product_is_low_on_stock'.tr,
                        style: robotoRegular.copyWith(fontSize: 15, color: t.textMuted),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),

                CustomButtonWidget(
                  buttonText: 'view_details'.tr,
                  radius: 14,
                  onPressed: () {
                    Get.find<ProfileController>().hideLowStockWarning();
                    Get.back();
                    Get.toNamed(RouteHelper.getLowStockRoute());
                  },
                ),

              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
