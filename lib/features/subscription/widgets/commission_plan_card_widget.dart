import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_store/features/auth/widgets/flow_widgets.dart';
import 'package:sixam_mart_store/features/menu/widgets/profile_tokens.dart';
import 'package:sixam_mart_store/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_store/util/styles.dart';

/// The commission plan card: the plan name, what it is for, the percentage in a soft green box and the explanation. Shown on the
/// "My business plan" page and in its plan-details tab.
class CommissionPlanCardWidget extends StatelessWidget {
  final String commissionPercentageText;
  const CommissionPlanCardWidget({super.key, required this.commissionPercentageText});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return FlowCard(
      radius: 20,
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Text(
          'commission_base_plan'.tr,
          style: robotoBold.copyWith(color: t.brandDark, fontSize: 18, height: 1.25),
        ),
        const SizedBox(height: 4),

        Text(
          'best_for_new_businesses_preferring_pay_as_you_earn'.tr,
          style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textMuted), textAlign: TextAlign.start,
        ),
        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: t.tileBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.tileBorder),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Wrap(
            alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10,
            children: [
              Text(
                '$commissionPercentageText %',
                style: robotoBold.copyWith(color: t.brandDark, fontSize: 26),
              ),

              Text(
                'commission_per_order'.tr,
                style: robotoMedium.copyWith(color: t.textSecondary, fontSize: 15),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Text(
          "${'vendor_will_pay'.tr} $commissionPercentageText% ${'commission_to'.tr} ${Get.find<SplashController>().configModel?.businessName ?? ''} ${'from_each_order_You_will_get_access_of_all'.tr}",
          style: robotoRegular.copyWith(fontSize: 14, height: 1.55, color: t.textSecondary), textAlign: TextAlign.start,
        ),

      ]),
    );
  }
}
